import '../models/knowledge_extended_models.dart';

// Energy: meditation, astrology, energy work and consciousness.
// Pictures, sources and links: lib/data/wissen/artikel_beilagen_*.dart.
// The reading time follows from the length of the text.

final List<KnowledgeEntry> energieKnowledgeComplete = [
  KnowledgeEntry(
    id: 'ene_006',
    world: 'energie',
    title: 'Zazen: Einfach sitzen',
    description:
        'Im Zen gibt es nichts zu erreichen. Du sitzt, atmest und lässt die '
        'Gedanken ziehen. Das ist einfach und trotzdem nicht leicht.',
    fullContent: '''
Zen kam im 12. und 13. Jahrhundert aus China nach Japan. Dort heißt es Chan, und beides geht auf das indische Wort für Versenkung zurück. Zazen bedeutet „Sitzen in Versenkung“. Es ist das Herz dieser Schule.

## Zwei Wege
Im Soto-Zen, das der Mönch Dogen begründete, wird „nur gesessen“. Auf Japanisch heißt das Shikantaza. Du übst nicht, um später erleuchtet zu werden. Für Dogen war das Sitzen selbst schon der Ausdruck des Erwachens. Im Rinzai-Zen beschäftigt man sich zusätzlich mit einem Koan. Das ist eine Frage, die der Verstand nicht lösen kann, etwa: Welches Geräusch macht eine einzelne klatschende Hand?

## So setzt du dich hin
- Nimm ein festes Kissen, damit das Becken höher liegt als die Knie. Ein Stuhl geht genauso, dann stehen beide Füße auf dem Boden.
- Richte den Rücken auf, als zöge dich ein Faden am Scheitel nach oben. Das Kinn ist leicht angezogen.
- Leg die linke Hand mit der Innenfläche nach oben in die rechte. Die Daumenspitzen berühren sich ganz leicht.
- Die Augen bleiben halb offen. Der Blick ruht etwa einen Meter vor dir auf dem Boden oder an der Wand.
- Atme durch die Nase. Zähle am Anfang die Ausatmungen von eins bis zehn und beginne dann wieder bei eins.

## Und die Gedanken?
Sie kommen. Dogen empfahl, das Nichtdenken zu denken. Gemeint ist: Du verfolgst einen Gedanken nicht, und du schiebst ihn auch nicht weg. Du merkst es, kehrst zur Haltung und zum Atem zurück und fängst wieder bei eins an. Dieses Zurückkommen ist die Übung. Wer hundertmal abschweift, kommt hundertmal zurück.

## Wie lange?
Zehn Minuten am Tag bringen mehr als eine Stunde am Sonntag. In Klöstern brennt ein Räucherstäbchen ab, das sind etwa 40 Minuten. Schmerzen in den Knien sind kein Zeichen von Fortschritt. Verändere dann die Haltung oder nimm einen Stuhl.

In vielen deutschen Städten gibt es Zen-Gruppen, die Anfänger einmalig kostenlos mitsitzen lassen. Gemeinsam ist Stille oft leichter auszuhalten als allein.
''',
    category: 'meditation',
    type: 'practice',
    tags: ['Zen', 'Zazen', 'Dogen', 'Meditation', 'Japan'],
    createdAt: DateTime(2024, 1, 22),
  ),
  KnowledgeEntry(
    id: 'ene_007',
    world: 'energie',
    title: 'Metta: Wohlwollen üben',
    description:
        'Eine Meditation, bei der du dir und anderen Gutes wünschst, sogar '
        'Menschen, die dich ärgern. Sie ist sehr alt und lässt sich sofort '
        'beginnen.',
    fullContent: '''
Metta ist ein Wort aus dem Pali. Man übersetzt es mit Wohlwollen, Freundlichkeit oder liebende Güte. Es meint nicht Verliebtheit und auch nicht, dass man alles gutheißen muss. Es ist der einfache Wunsch, dass es jemandem gut geht.

Der Überlieferung nach gab der Buddha diese Übung Mönchen, die sich im Wald vor Geistern fürchteten. Er schickte sie mit ihr zurück, und aus der Angst wurde Frieden. Das Metta-Sutta vergleicht die Haltung mit einer Mutter, die ihr einziges Kind schützt.

## Die Übung
Setz dich bequem hin, atme ein paar Mal durch und sprich innerlich langsam diese Sätze:

- Möge ich glücklich sein.
- Möge ich gesund sein.
- Möge ich sicher sein.
- Möge ich mit Leichtigkeit leben.

Danach wünschst du dasselbe der Reihe nach einem Menschen, den du magst, dann einem, der dir gleichgültig ist, vielleicht der Frau an der Kasse, dann jemandem, mit dem es schwierig ist, und am Ende allen Wesen.

Fang beim schwierigen Menschen klein an. Nimm den Kollegen, der nervt, und nicht den, der dich am tiefsten verletzt hat. Niemand muss für diese Übung eine Grenze aufgeben, die ihn schützt.

## Wenn nichts zu spüren ist
Das ist normal. Es geht um die Absicht und nicht um ein warmes Gefühl auf Bestellung. Vielen fällt gerade der erste Schritt schwer, sich selbst etwas Gutes zu wünschen. Dann beginne mit einem Haustier oder einem Kind und kehre später zu dir zurück.

## Was man gemessen hat
Die Psychologin Barbara Fredrickson ließ 2008 in einer Firma die Hälfte von 139 Freiwilligen einige Wochen Metta üben. Sie berichteten nach und nach von mehr angenehmen Gefühlen im Alltag und fühlten sich anderen stärker verbunden. Es ist eine einzelne Studie mit Selbstauskünften, aber sie passt zu dem, was Übende seit 2.500 Jahren sagen.

## Im Alltag
Probier es in der Bahn. Such dir einen fremden Menschen aus und wünsche ihm still einen guten Tag. Niemand merkt es. Aber achte einmal darauf, was sich in deinem eigenen Gesicht verändert.
''',
    category: 'meditation',
    type: 'practice',
    tags: ['Metta', 'Mitgefühl', 'Meditation', 'Buddhismus', 'liebende Güte'],
    createdAt: DateTime(2024, 1, 23),
  ),
  KnowledgeEntry(
    id: 'ene_008',
    world: 'energie',
    title: 'Transzendentale Meditation',
    description:
        'Zweimal am Tag 20 Minuten mit einem Mantra. Durch die Beatles wurde '
        'die Methode weltbekannt. Was sie kostet und was man über sie wissen '
        'sollte.',
    fullContent: '''
In den 1950er Jahren begann der Inder Maharishi Mahesh Yogi, eine einfache Form der Mantra-Meditation zu lehren. 1967 lernten die Beatles ihn kennen und reisten Anfang 1968 zu ihm nach Rishikesh. Dort schrieben sie viele Lieder für ihr weißes Album. Danach wollten plötzlich sehr viele Menschen meditieren.

## Wie sie geht
Man sitzt zweimal am Tag etwa 20 Minuten mit geschlossenen Augen und denkt ein Mantra. Das ist ein Klang ohne besondere Bedeutung. Man zwingt sich nicht zur Konzentration. Wird das Mantra leiser oder verschwindet es, lässt man es geschehen. Kommt ein Gedanke, kehrt man sanft zurück.

Das Mantra erhält man von einem Lehrer, zusammen mit einer kleinen Feier, bei der den früheren Meistern gedankt wird. Man soll es für sich behalten. Frühere Lehrer haben erzählt, dass die Mantras nach festen Listen vergeben werden, etwa nach Alter. Ganz so persönlich, wie viele glauben, sind sie demnach nicht.

## Die Kosten
Der Einstieg kostet je nach Land und Einkommen mehrere Hundert Euro. Das ist die häufigste Kritik. Befürworter sagen, dafür gebe es lebenslange Begleitung.

## Wirkung und Behauptungen
Viele Übende fühlen sich ruhiger und schlafen besser. Einige Studien fanden einen etwas niedrigeren Blutdruck. Ein Teil davon wurde von Menschen durchgeführt, die der Organisation nahestehen. Eine unabhängige Auswertung von 2014 fand für Meditation mit Mantra nur schwache Hinweise auf eine Wirkung bei seelischem Stress. Ein Medikament gegen Bluthochdruck darfst du deshalb nie allein absetzen.

Die Organisation hat auch weit größere Versprechen gemacht: Fortgeschrittene könnten schweben, und wenn genug Menschen gemeinsam meditieren, sinke die Kriminalität einer ganzen Stadt. Vom Schweben gibt es nur Bilder, auf denen Menschen im Sitzen hüpfen. Die Berechnungen zur Kriminalität überzeugten unabhängige Fachleute nicht.

## Ohne Geld ausprobieren
Der Arzt Herbert Benson untersuchte die Methode und beschrieb danach eine schlichte Form für jeden. Wähle ein ruhiges Wort, zum Beispiel „eins“ oder „Frieden“. Sag es beim Ausatmen innerlich, zehn bis 20 Minuten lang, und kehre ohne Ärger zurück, wenn du abschweifst.
''',
    category: 'meditation',
    type: 'practice',
    tags: ['TM', 'Maharishi', 'Mantra', 'Beatles', 'Meditation'],
    createdAt: DateTime(2024, 1, 24),
  ),
  KnowledgeEntry(
    id: 'ene_009',
    world: 'energie',
    title: 'Die Chakren: Alte Lehre und neue Farben',
    description:
        'Sieben Räder vom Becken bis zum Scheitel. Die bekannten '
        'Regenbogenfarben stammen allerdings nicht aus Indien. Eine kleine '
        'Geschichte mit Übung.',
    fullContent: '''
Chakra heißt auf Sanskrit „Rad“ oder „Kreis“. In tantrischen Schriften Indiens sind es Orte im Körper, auf die man sich bei der Meditation richtet. Man stellt sich dort Lotosblüten mit Buchstaben, Göttern und Klängen vor.

## Wie viele sind es?
Das hängt vom Text ab. Es gibt Systeme mit vier, fünf, sechs, neun oder mehr Chakren, auch im tibetischen Buddhismus. Die heute bekannte Reihe von sechs Stellen und der Krone darüber steht in einer Schrift von 1577, dem Shat Chakra Nirupana. Sir John Woodroffe übersetzte sie 1919 ins Englische und machte sie damit im Westen berühmt.

## Wie der Regenbogen dazukam
In der alten Schrift ist das Wurzelchakra gelb gemalt und das Herzchakra rauchfarben. Der Theosoph Charles Leadbeater beschrieb 1927 eigene Wahrnehmungen von bunten Wirbeln. Die Regenbogenfarben kamen erst im 20. Jahrhundert hinzu. Zusammen mit der Liste seelischer Eigenschaften tauchen sie zum ersten Mal 1977 in einem Buch auf. Auch die Zuordnung zu Drüsen, Edelsteinen und seelischen Themen ist ein Werk des 20. Jahrhunderts. Sie ist deshalb nicht wertlos. Es ist nur gut zu wissen, dass sie neu ist.

## Die sieben in kurzer Form
- **Wurzel, Muladhara:** Halt, Sicherheit, Boden unter den Füßen
- **Sakral, Svadhisthana:** Gefühl, Lust, Schöpferkraft
- **Nabel, Manipura:** Wille und Selbstvertrauen
- **Herz, Anahata:** Mitgefühl und Verbundenheit
- **Kehle, Vishuddha:** Ausdruck und Wahrheit
- **Stirn, Ajna:** Einsicht
- **Krone, Sahasrara:** Verbindung mit dem Ganzen

## Gibt es sie wirklich?
Ein Arzt findet beim Operieren kein Chakra. In den Schriften sind sie auch nicht als Organ gemeint, sondern als Bild für die innere Arbeit. An mehreren dieser Stellen spüren Menschen Gefühle besonders stark: den Kloß im Hals, die Enge in der Brust, die Schmetterlinge im Bauch. Daran kannst du gut anknüpfen. Für Diagnosen taugt das System nicht, und ein „blockiertes Chakra“ ist kein medizinischer Befund.

## Eine Übung
Leg eine Hand auf die Stelle, die sich gerade am engsten anfühlt. Atme zehnmal ruhig dorthin. Frag dann: Was brauche ich hier? Schreib das erste Wort auf, das kommt.
''',
    category: 'meditation',
    type: 'practice',
    tags: ['Chakren', 'Tantra', 'Yoga', 'Energie', 'Leadbeater'],
    createdAt: DateTime(2024, 1, 25),
  ),
  KnowledgeEntry(
    id: 'ene_010',
    world: 'energie',
    title: 'Trataka: Der Blick in die Kerze',
    description:
        'Eine Übung aus dem Hatha Yoga, bei der du ruhig auf einen Punkt '
        'schaust. Sie sammelt den Geist in wenigen Minuten.',
    fullContent: '''
Trataka bedeutet „schauen“ oder „starren“. Die Hatha Yoga Pradipika, ein Lehrbuch aus dem 15. Jahrhundert, zählt es zu den sechs Reinigungen. Man soll ohne zu blinzeln auf einen kleinen Punkt sehen, bis Tränen kommen. Als Ziel nannte der Text gesunde Augen und einen wachen Geist.

Heute üben es viele aus einem anderen Grund. Wenn die Augen zur Ruhe kommen, werden oft auch die Gedanken langsamer. Wer sich beim Sitzen mit geschlossenen Augen schwertut, hat hier etwas, woran er sich halten kann.

## So geht es mit einer Kerze
- Stell eine Kerze etwa eine Armlänge bis zwei Meter vor dich, die Flamme auf Augenhöhe. Es sollte nicht ziehen und der Raum nicht völlig dunkel sein.
- Setz dich aufrecht hin und atme ruhig.
- Schau auf die Spitze des Dochts, ohne dich anzustrengen. Blinzeln ist erlaubt. Du musst nichts erzwingen.
- Nach ein bis drei Minuten schließt du die Augen. Du siehst ein Nachbild der Flamme. Halte es sanft, bis es verblasst.
- Wiederhole das zwei- bis dreimal und leg dann die warmen Handflächen kurz über die geschlossenen Augen.

Statt der Kerze gehen auch ein schwarzer Punkt auf Papier, ein Blatt, ein Yantra oder der Horizont.

## Was dabei passiert
Das Nachbild entsteht auf der Netzhaut, weil die gereizten Sinneszellen kurz ermüden. Manche sehen zusätzlich Farben oder Formen. Bei gleichförmigen Reizen füllt das Gehirn die Lücken selbst. Beides ist harmlos. Für bessere Augen oder eine Korrektur von Kurzsichtigkeit gibt es keinen guten Nachweis.

## Wann du es lassen solltest
Menschen mit Epilepsie sollten nicht in eine flackernde Flamme schauen. Bei Glaukom, einer Erkrankung der Netzhaut, starken Kopfschmerzen oder nach einer Operation am Auge frag vorher in der Augenarztpraxis. Schau niemals in die Sonne. Das kann das Auge für immer schädigen, auch wenn alte Anleitungen es empfehlen. Trag Kontaktlinsen besser nicht, weil die Augen austrocknen. Und lass die Kerze nicht allein brennen, falls du danach auf dem Kissen einschläfst.

Fünf Minuten am Abend genügen. Es ist eine gute Brücke zwischen dem Bildschirm und der Nacht.
''',
    category: 'meditation',
    type: 'practice',
    tags: ['Trataka', 'Kerze', 'Konzentration', 'Hatha Yoga'],
    createdAt: DateTime(2024, 1, 26),
  ),
  KnowledgeEntry(
    id: 'ene_011',
    world: 'energie',
    title: 'Body Scan und Achtsamkeit: Reise durch den Körper',
    description:
        'Aus einer buddhistischen Übung wurde ein Kurs, den sogar Kliniken '
        'anbieten. Wie Achtsamkeit geht, was sie kann und was nicht.',
    fullContent: '''
Du stehst unter der Dusche und bist in Gedanken schon im Büro. Das Wasser hast du kaum bemerkt. Achtsamkeit heißt, das zu merken und zurückzukommen: mit Absicht, in diesem Moment und ohne gleich zu bewerten.

## Vom Kloster in die Klinik
Die Wurzel liegt im Buddhismus. Eine alte Lehrrede nennt vier Felder der Achtsamkeit: den Körper, die Empfindungen, den Geisteszustand und die Dinge, die im Geist auftauchen. 1979 entwickelte der Biologe Jon Kabat-Zinn an einer Klinik in Massachusetts daraus einen Kurs ohne Religion, zuerst für Menschen mit Schmerzen. Er heißt MBSR, auf Deutsch Stressbewältigung durch Achtsamkeit, und dauert acht Wochen. Viele deutsche Krankenkassen zahlen einen Zuschuss. Frag bei deiner nach.

## Zwei kleine Übungen für den Anfang
- **Drei Minuten Pause:** Eine Minute spüren, wie es dir geht. Eine Minute nur atmen. Eine Minute den ganzen Körper fühlen.
- **Eine Sache ganz tun:** Trink die erste Tasse Kaffee ohne Handy. Wärme, Geruch, Geschmack. Mehr nicht.

## Die Reise durch den Körper
Das ist die wichtigste Übung des Kurses, auf Englisch Body Scan. Leg dich auf den Rücken und lass die Arme neben dir ruhen. Richte die Aufmerksamkeit auf die Zehen des linken Fußes. Was spürst du dort? Wärme, Druck, vielleicht gar nichts? Alles ist richtig. Wandere langsam weiter: Fuß, Unterschenkel, Knie, Oberschenkel. Dann das rechte Bein, Becken, Bauch, Rücken, Brust, Hände, Arme, Schultern, Hals und Gesicht. Am Ende spürst du den ganzen Körper auf einmal. Nimm dir zehn bis 30 Minuten Zeit. In der App gibt es dafür eine geführte Fassung.

## Was sie bringt
Eine Auswertung von Studien zu chronischen Schmerzen fand 2017 eine kleine Besserung, dazu weniger gedrückte Stimmung und mehr Lebensqualität. Bei Menschen, die schon mehrere Depressionen hatten, kann ein verwandter Kurs vor einem Rückfall schützen. Wunder sind nicht zu erwarten. Die Wirkung ist etwa so groß wie bei Bewegung oder anderen Verfahren.

## Was man oft verschweigt
Einige Menschen fühlen sich beim Meditieren schlechter, bekommen Angst oder Erinnerungen, die überwältigen. Dann hör auf, öffne die Augen, bewege dich und sprich mit jemandem. Wer gerade eine schwere Depression oder Psychose hat, sollte das nur mit Begleitung tun.

Und noch etwas: Wenn deine Arbeit dich krank macht, ist mehr Achtsamkeit nicht die ganze Lösung. Manchmal zeigt sie dir gerade, dass sich außen etwas ändern muss.
''',
    category: 'meditation',
    type: 'practice',
    tags: ['Achtsamkeit', 'MBSR', 'Kabat-Zinn', 'Stress', 'Alltag'],
    createdAt: DateTime(2024, 1, 27),
  ),
  KnowledgeEntry(
    id: 'ene_012',
    world: 'energie',
    title: 'Mantras: Klänge, die den Geist halten',
    description:
        'Om, Gayatri, Om Mani Padme Hum. Woher diese Silben kommen, was sie '
        'bedeuten und warum das Wiederholen ruhiger macht.',
    fullContent: '''
Das Wort Mantra kommt aus dem Sanskrit und wird meist als „Werkzeug des Denkens“ erklärt. Es ist eine Silbe oder ein Vers, den man laut, leise oder nur im Kopf wiederholt. Die ältesten stehen in den Veden und sind über 3.000 Jahre alt.

## Drei bekannte Mantras
- **Om:** In der Mandukya-Upanishad steht die Silbe für alles, was war, ist und sein wird. Sie besteht aus drei Lauten, A, U und M, für Wachen, Träumen und Tiefschlaf. Die Stille danach gilt als der vierte Teil.
- **Gayatri:** Ein Vers aus dem Rigveda an die Sonne. Sinngemäß: Wir meditieren über das herrliche Licht des göttlichen Savitri, möge es unser Denken anregen. Viele Hindus sprechen ihn jeden Morgen.
- **Om Mani Padme Hum:** Das Mantra des Mitgefühls im tibetischen Buddhismus. „Mani“ bedeutet Juwel und „padme“ Lotos. Eine wörtliche Übersetzung trifft es nicht ganz, denn jede Silbe steht für eine Eigenschaft, die man entwickeln möchte.

## Auch anderswo wird wiederholt
Im Christentum gibt es den Rosenkranz und das Herzensgebet, im Islam den Dhikr mit den Namen Gottes. Fast immer gehören Perlen dazu. Eine indische Mala hat 108 Stück.

## Warum es beruhigt
Italienische Forscher ließen 2001 gesunde Menschen das Ave Maria auf Latein und ein Yoga-Mantra sprechen. Bei beiden atmeten sie von selbst nur noch etwa sechsmal in der Minute. Das ist langsam. Herzschlag und Blutdruck schwangen dabei im gleichen Takt, und der Körper konnte den Druck besser regeln. Offenbar haben Menschen in verschiedenen Religionen denselben guten Rhythmus gefunden.

Darüber hinaus wird vieles behauptet, zum Beispiel dass bestimmte Silben Organe heilen. Dafür gibt es keinen Nachweis.

## So beginnst du
Wähle einen Klang, der dir etwas bedeutet. Es darf auch ein deutsches Wort sein. Sprich ihn beim Ausatmen. Wandere mit den Fingern eine Perle weiter oder zähle die Fingerglieder. Nach zehn Minuten wirst du still und hörst nach. Wenn das Mantra aus einer fremden Religion kommt, nimm dir einen Moment, um zu lesen, was es den Menschen dort bedeutet.
''',
    category: 'meditation',
    type: 'practice',
    tags: ['Mantra', 'Om', 'Gayatri', 'Japa', 'Klang'],
    createdAt: DateTime(2024, 1, 28),
  ),
  KnowledgeEntry(
    id: 'ene_013',
    world: 'energie',
    title: 'Gehmeditation: Schritt für Schritt',
    description:
        'Für alle, die nicht still sitzen mögen. Langsames Gehen ist in vielen '
        'Traditionen eine Übung, von buddhistischen Klöstern bis zum Labyrinth '
        'in Chartres.',
    fullContent: '''
Meditieren heißt nicht unbedingt sitzen. In buddhistischen Schriften werden vier Haltungen genannt: gehen, stehen, sitzen, liegen. Im Zen wechselt man zwischen zwei Sitzzeiten in ein sehr langsames Gehen, das Kinhin. Ein Schritt dauert dort manchmal einen ganzen Atemzug.

## Die Form von Thich Nhat Hanh
Der vietnamesische Mönch Thich Nhat Hanh, der 2022 starb, machte die Übung im Westen beliebt. Er ließ die Menschen ganz natürlich gehen, oft gemeinsam und draußen. Er sagte, man solle gehen, als küsse man mit den Füßen die Erde.

## So kannst du es üben
- Such dir eine Strecke von zehn bis 20 Schritten, im Flur oder im Park.
- Bleib erst stehen und spüre, wie dein Gewicht auf beide Füße verteilt ist.
- Geh langsamer als sonst. Nimm wahr: Ferse hebt sich, Bein schwingt, Fuß setzt auf, Gewicht kommt an.
- Zähle, wie viele Schritte in einen Atemzug passen, ohne ihn zu verändern. Vielleicht drei beim Einatmen und vier beim Ausatmen.
- Am Ende der Strecke hältst du an, drehst dich bewusst um und gehst zurück.

Bist du mit Schmerzen oder im Rollstuhl unterwegs, geht es genauso mit den Händen an den Rädern oder mit einer Bewegung der Arme.

## Das Labyrinth
Im Boden der Kathedrale von Chartres liegt seit Anfang des 13. Jahrhunderts ein Labyrinth von gut zwölf Metern Durchmesser. Es hat keine Sackgassen. Ein einziger Weg führt in vielen Wendungen zur Mitte. Oft wird erzählt, Pilger hätten es auf Knien als Ersatz für die Reise nach Jerusalem zurückgelegt. Aus dem Mittelalter ist das nicht überliefert, davon liest man erst viel später. Schön ist der Gedanke trotzdem. Heute kann man es an bestimmten Tagen begehen. Auch in Deutschland gibt es viele Labyrinthe in Gärten und Parks.

## Was es bringt
Gehen tut Herz, Rücken und Stimmung gut, das ist bestens untersucht. Das langsame, aufmerksame Gehen eignet sich besonders, wenn du unruhig bist oder beim Sitzen grübelst. Fang mit dem Weg zur Bushaltestelle an. Steck das Handy in die Tasche und geh die ersten hundert Schritte mit den Füßen statt mit dem Kopf.
''',
    category: 'meditation',
    type: 'practice',
    tags: ['Gehmeditation', 'Kinhin', 'Thich Nhat Hanh', 'Labyrinth', 'Natur'],
    createdAt: DateTime(2024, 1, 29),
  ),
  KnowledgeEntry(
    id: 'ene_014',
    world: 'energie',
    title: 'Atem und Kälte: Die Methode von Wim Hof',
    description:
        'Der Niederländer sitzt stundenlang im Eis und sagt, das könne jeder '
        'lernen. Was im Labor herauskam und warum du nie im Wasser üben darfst.',
    fullContent: '''
Wim Hof wurde 1959 in den Niederlanden geboren. Er stieg in kurzen Hosen auf hohe Berge und saß fast zwei Stunden in einer Kiste voll Eis. Nach dem Tod seiner Frau suchte er nach eigenen Worten Halt in der Kälte. Heute verkauft er Kurse und eine App.

## Die drei Teile
Seine Methode besteht aus Atmung, Kälte und innerer Einstellung. Bei der Atmung holt man etwa 30-mal tief Luft, atmet aus und hält dann an, bis der Drang zu atmen kommt. Danach ein tiefer Atemzug und noch einmal kurz halten. Es kribbelt in den Händen, manchen wird schwindlig, viele fühlen sich danach wach und ruhig. Er selbst verweist auf Tummo, die innere Hitze tibetischer Yogis. Dort arbeitet man allerdings mit anderen Bildern und Atemtechniken.

## Was im Labor geschah
An der Universität in Nijmegen spritzte man 2014 gesunden Männern Bestandteile von Bakterien. Zwölf hatten zehn Tage mit Hof geübt. Sie schütteten viel Adrenalin aus, hatten weniger Entzündungsstoffe im Blut und fühlten sich weniger krank als die Vergleichsgruppe. Das war überraschend, weil man glaubte, dieses System lasse sich nicht willentlich beeinflussen.

2024 wertete man acht Studien aus. Sie deuten auf weniger Entzündung hin. Es waren aber wenige und fast nur gesunde, junge Männer. Ob die Methode bei einer Krankheit hilft, weiß man noch nicht. Für bessere sportliche Leistung waren die Ergebnisse gemischt.

## Warum es gefährlich werden kann
Wer schnell tief atmet, hat nicht mehr Sauerstoff im Blut, sondern weniger Kohlendioxid. Damit fehlt das Signal, das dich zum Luftholen zwingt. Du kannst ohne Vorwarnung ohnmächtig werden. Im Wasser bedeutet das Ertrinken. Mehrere Menschen sind so gestorben.

- Übe die Atmung nie im Wasser, unter der Dusche, am Steuer oder im Stehen.
- Übe sie nicht bei Epilepsie, Herzkrankheit, hohem Blutdruck oder in der Schwangerschaft.
- Geh nie allein in eiskaltes Wasser. Der Kälteschock kann das Herz aus dem Takt bringen.

## Ein harmloser Einstieg
Dreh am Ende deiner warmen Dusche das Wasser für 15 Sekunden kühl und atme dabei langsam aus. Das reicht für den Anfang. Wenn du Herzprobleme hast, frag vorher deine Ärztin oder deinen Arzt.
''',
    category: 'meditation',
    type: 'practice',
    tags: ['Wim Hof', 'Atmung', 'Kälte', 'Immunsystem', 'Sicherheit'],
    createdAt: DateTime(2024, 2, 1),
  ),
  KnowledgeEntry(
    id: 'ene_015',
    world: 'energie',
    title: 'Yoga Nidra: Der Schlaf der Yogis',
    description:
        'Du liegst bequem, eine Stimme führt dich durch den Körper, und du '
        'bleibst an der Schwelle zum Schlaf. So entspannt man, ohne etwas zu '
        'leisten.',
    fullContent: '''
Yoga Nidra heißt „Schlaf des Yoga“. In alten indischen Epen ist es der Schlaf des Gottes Vishnu, der zwischen zwei Weltzeiten auf einer Schlange ruht. In späteren Schriften bezeichnet es einen Zustand tiefster Versenkung.

Die Übung, die du heute kennst, ist jung. Der indische Lehrer Swami Satyananda Saraswati stellte sie 1976 in einem Buch vor. Er verband alte Vorstellungen mit der westlichen Entspannung seiner Zeit, die ihrerseits ähnlich durch den Körper wandert.

## So läuft es ab
- Du legst dich auf den Rücken, deckst dich zu und bewegst dich nicht mehr.
- Du nimmst dir einen kurzen Satz vor, den Sankalpa, zum Beispiel: Ich gehe freundlich mit mir um.
- Die Stimme nennt Körperteile in rascher Folge, und du denkst nur dorthin.
- Du beobachtest den Atem, oft zählst du rückwärts.
- Du spürst Gegensätze wie schwer und leicht oder warm und kalt.
- Es folgen Bilder: ein Berg, ein Licht, das Meer.
- Am Ende wiederholst du deinen Satz und kommst langsam zurück.

Das dauert 20 bis 45 Minuten. Falls du einschläfst, hast du den Schlaf wohl gebraucht.

## Ersetzt es den Schlaf?
Oft liest man, eine Stunde Yoga Nidra sei so erholsam wie vier Stunden Schlaf. Das stand früher auch hier. Für diese Rechnung gibt es keinen Nachweis. Im Schlaf laufen Vorgänge ab, die keine Entspannung ersetzt, etwa die Reinigung des Gehirns und das Festigen von Erinnerungen. Yoga Nidra kann müde Stunden überbrücken und das Einschlafen erleichtern. Wer regelmäßig zu wenig schläft, braucht mehr Schlaf.

## Was man untersucht hat
In einer kleinen Studie mit acht erfahrenen Lehrern wurde 2002 bei dieser Übung mehr von dem Botenstoff Dopamin frei als beim bloßen Zuhören. Andere kleine Studien berichten von besserem Schlaf bei Menschen mit Schlafstörungen. Das klingt gut, muss aber an größeren Gruppen geprüft werden.

## Für wen es nicht passt
Manche fühlen sich beim Liegen mit geschlossenen Augen ausgeliefert, vor allem nach schlimmen Erlebnissen. Dann lass die Augen offen, setz dich hin oder hör einfach auf. Wer seit Wochen schlecht schläft, sollte das ärztlich abklären.
''',
    category: 'meditation',
    type: 'practice',
    tags: ['Yoga Nidra', 'Entspannung', 'Schlaf', 'Sankalpa', 'Satyananda'],
    createdAt: DateTime(2024, 2, 2),
  ),
  KnowledgeEntry(
    id: 'ene_016',
    world: 'energie',
    title: 'Das Geburtshoroskop verstehen',
    description:
        'Zeichen, Planeten, Häuser und Aspekte: So ist die Karte aufgebaut, '
        'die den Himmel im Moment deiner Geburt zeigt.',
    fullContent: '''
Ein Horoskop ist zuerst einmal eine Zeichnung. Sie zeigt, wo Sonne, Mond und Planeten standen, als du geboren wurdest, gesehen von deinem Geburtsort. Diese Stellungen lassen sich genau berechnen. Was sie bedeuten, ist Deutung.

## Vier Bausteine
- **Zeichen:** Der Weg der Sonne am Himmel wird in zwölf gleiche Teile zu je 30 Grad geteilt. Die Zählung beginnt am Frühlingspunkt. Die Zeichen beschreiben das Wie.
- **Planeten:** Sie stehen für Kräfte in dir, zum Beispiel Venus für Nähe und Mars für Durchsetzung. Sie sind das Was. Auch Sonne und Mond zählen in der Astrologie dazu.
- **Häuser:** Der Himmel wird ein zweites Mal geteilt, diesmal nach der Drehung der Erde. Die zwölf Häuser sind Lebensbereiche wie Geld, Familie, Partnerschaft oder Beruf. Sie sind das Wo.
- **Aspekte:** Das sind Winkel zwischen den Planeten. 120 Grad gelten als leicht, 90 Grad als Reibung.

## Warum du die Uhrzeit brauchst
Die Erde dreht sich alle vier Minuten um ein Grad. Aszendent und Häuser hängen deshalb stark von der Geburtszeit ab. Sie steht oft in der Geburtsurkunde oder im Mutterpass, sonst hilft das Standesamt am Geburtsort. Ohne Uhrzeit lassen sich die Zeichen der Planeten trotzdem bestimmen. Nur beim Mond kann es knapp werden.

## Zeichen und Sternbilder
Vor gut 2.000 Jahren lagen die Zeichen etwa auf den gleichnamigen Sternbildern. Weil die Erdachse langsam taumelt, sind sie inzwischen fast um ein ganzes Zeichen verschoben. Die westliche Astrologie bleibt bei den Jahreszeiten, die indische richtet sich nach den Sternen. Beides ist bekannt und kein Rechenfehler.

## Was die Forschung sagt
In kontrollierten Versuchen konnten Astrologen Horoskope nicht besser den richtigen Menschen zuordnen als der Zufall. Ein bekannter Versuch dieser Art erschien 1985 in der Zeitschrift Nature. Für viele bleibt das Horoskop trotzdem wertvoll, als Sprache, um über sich nachzudenken.

## Ein guter Einstieg
Lass dir in der App dein Horoskop berechnen und schau zuerst nur auf drei Punkte: Sonne, Mond und Aszendent. Frag dich bei jedem: Wo erkenne ich mich, und wo gar nicht? Beides ist aufschlussreich.
''',
    category: 'astrology',
    type: 'article',
    tags: ['Horoskop', 'Geburt', 'Tierkreis', 'Häuser', 'Aspekte'],
    createdAt: DateTime(2024, 2, 3),
  ),
  KnowledgeEntry(
    id: 'ene_017',
    world: 'energie',
    title: 'Die Planeten in der Astrologie',
    description:
        'Zehn Himmelskörper als zehn innere Stimmen. Was Merkur, Saturn und '
        'die anderen bedeuten und was sie am Himmel wirklich sind.',
    fullContent: '''
Schon in Babylon beobachteten Priester fünf Lichter, die zwischen den festen Sternen wanderten. Das griechische Wort Planet heißt Wanderer. Zusammen mit Sonne und Mond waren es sieben, und nach ihnen sind bis heute die Wochentage benannt. Uranus, Neptun und Pluto kamen erst nach der Erfindung des Fernrohrs dazu.

## Die schnellen, persönlichen
- **Sonne:** Kern, Lebenskraft, das, wofür du stehst
- **Mond:** Gefühl, Gewohnheit, was dir Geborgenheit gibt
- **Merkur:** Denken, Sprechen, Lernen. Er umrundet die Sonne in 88 Tagen.
- **Venus:** Liebe, Geschmack, Wert
- **Mars:** Antrieb, Mut, Wut. Sein Umlauf dauert knapp zwei Jahre.

## Die gesellschaftlichen
- **Jupiter:** Wachstum, Sinn, Glück. Er braucht etwa zwölf Jahre, also ein Jahr je Zeichen.
- **Saturn:** Grenze, Verantwortung, Geduld. Ein Umlauf dauert 29 Jahre.

## Die langsamen, die ganze Jahrgänge teilen
- **Uranus:** Umbruch und Freiheit, entdeckt 1781, in der Zeit der großen Revolutionen
- **Neptun:** Traum, Mitgefühl, Täuschung, entdeckt 1846
- **Pluto:** Macht und Verwandlung, entdeckt 1930

Seit 2006 gilt Pluto für Astronomen als Zwergplanet. In der Astrologie hat sich dadurch nichts geändert, weil die Größe dort keine Rolle spielt.

## Wie man sie liest
Ein Planet ist das Was, das Zeichen das Wie, das Haus das Wo. Mars im Krebs im zehnten Haus könnte man so übersetzen: Durchsetzung, die über Gefühl und Fürsorge läuft und sich im Beruf zeigt. Probier es mit einem eigenen Planeten. Es ist wie Sätze bauen in einer neuen Sprache.

## Wirken sie wirklich?
Eine Kraft, mit der ein ferner Planet den Charakter formt, kennt die Physik nicht. Die Anziehung des Mars auf ein Neugeborenes ist winzig. Viele Astrologen sagen deshalb, die Planeten verursachen nichts, sondern zeigen etwas an, so wie eine Uhr die Zeit anzeigt und nicht macht. Beweisen lässt sich das nicht. Als Bilder für innere Kräfte sind die Planeten aber seit Jahrtausenden im Gebrauch, und jeder von ihnen erzählt eine Geschichte, die man kennt.
''',
    category: 'astrology',
    type: 'article',
    tags: ['Planeten', 'Astrologie', 'Merkur', 'Saturn', 'Pluto'],
    createdAt: DateTime(2024, 2, 4),
  ),
  KnowledgeEntry(
    id: 'ene_018',
    world: 'energie',
    title: 'Der Mond und seine Phasen',
    description:
        'Warum er sich verändert, was Menschen mit seinem Rhythmus verbinden '
        'und was Forscher über Mond und Schlaf herausgefunden haben.',
    fullContent: '''
Der Mond leuchtet nicht selbst. Die Sonne bescheint immer eine Hälfte von ihm. Weil er in gut vier Wochen um uns wandert, sehen wir davon mal mehr und mal weniger. Von einem Neumond zum nächsten vergehen im Mittel 29,5 Tage. Mit dem Schatten der Erde hat das nichts zu tun. Der trifft ihn nur bei einer Mondfinsternis.

## Zu- oder abnehmend?
Auf der Nordhalbkugel ist beim zunehmenden Mond die rechte Seite hell. Du siehst ihn am Nachmittag und Abend. Beim abnehmenden Mond ist es die linke, und er steht morgens am Himmel.

## Wofür die Phasen stehen
- **Neumond:** Stille und Neubeginn. Viele schreiben jetzt einen Vorsatz auf.
- **Zunehmender Mond:** aufbauen, lernen, sammeln
- **Vollmond:** Fülle, Klarheit, Dank. Was ist gereift?
- **Abnehmender Mond:** loslassen, aufräumen, ausruhen

Der Mond durchläuft außerdem alle zwölf Zeichen und bleibt in jedem etwa zweieinhalb Tage. In unserem Mondkalender siehst du, wo er heute steht.

## Was stimmt an den Erzählungen?
Die Gezeiten macht der Mond tatsächlich, zusammen mit der Sonne. Beim Schlaf gibt es eine spannende Studie. Forscher gaben 2021 Menschen in Argentinien und in Seattle Messgeräte fürs Handgelenk. In den Nächten vor dem Vollmond gingen sie später ins Bett und schliefen kürzer, sogar in der Stadt. Das mag aus einer Zeit stammen, in der helles Mondlicht den Abend verlängerte.

Keinen Zusammenhang fand man dagegen bei Geburten, Operationen oder Unfällen, obwohl man sehr große Zahlen ausgewertet hat. Vermutlich merkt man sich die unruhige Nacht bei Vollmond und vergisst die ruhige. Einen Arzttermin solltest du nicht nach dem Mond verschieben.

## Ein einfaches Ritual
Schreib bei Neumond einen Satz auf, was in diesem Monat wachsen soll. Lies ihn bei Vollmond wieder. Was ist geschehen, was nicht? So wird aus dem Mond eine Uhr, die dich alle zwei Wochen freundlich daran erinnert, kurz innezuhalten. Dafür muss er nichts bewirken. Es reicht, dass er verlässlich wiederkommt.
''',
    category: 'astrology',
    type: 'practice',
    tags: ['Mond', 'Vollmond', 'Neumond', 'Schlaf', 'Rituale'],
    createdAt: DateTime(2024, 2, 5),
  ),
  KnowledgeEntry(
    id: 'ene_019',
    world: 'energie',
    title: 'Rückläufiger Merkur',
    description:
        'Drei- bis viermal im Jahr scheint Merkur am Himmel rückwärts zu '
        'laufen. Was dahintersteckt und warum viele dann keine Verträge '
        'unterschreiben.',
    fullContent: '''
Das Telefon fällt aus, der Zug hat Verspätung, eine Nachricht geht an die falsche Person. „Merkur ist rückläufig“, sagt dann jemand. Was ist damit gemeint?

## Was am Himmel geschieht
Merkur dreht nicht um. Er umrundet die Sonne in 88 Tagen und überholt uns dabei auf der Innenbahn. Wenn er an uns vorbeizieht, sieht es vor dem Hintergrund der Sterne so aus, als wandere er rückwärts. Du kennst das aus dem Zug: Überholst du einen langsameren, scheint der nach hinten zu gleiten. Der Effekt dauert rund drei Wochen und kommt drei- bis viermal im Jahr vor.

Schon die Babylonier notierten diese Schleifen. Lange waren sie ein Rätsel. Erst als man die Sonne in die Mitte setzte, ergaben sie sich von selbst.

## Was die Astrologie daraus liest
Merkur steht für Sprache, Handel, Reisen und Technik. Läuft er scheinbar zurück, soll es dort haken. Geraten wird, nichts Neues zu beginnen und stattdessen Dinge mit „wieder“ zu tun: überarbeiten, noch einmal lesen, alte Freunde anrufen, Daten sichern.

Richtig bekannt wurde diese Regel erst durch Zeitschriften und das Internet.

## Geht dann wirklich mehr schief?
Ein Nachweis dafür ist nicht bekannt. Merkur ist zusammengerechnet etwa ein Fünftel des Jahres rückläufig. Pannen gibt es immer. Wenn man sie gerade erwartet, bemerkt man sie stärker und erzählt davon. Psychologen nennen das Bestätigungsfehler.

## Was du daraus machen kannst
Drei Wochen, in denen man zweimal liest, bevor man etwas abschickt, schaden niemandem. Du kannst die Zeit als Erinnerung nutzen:

- Sichere deine Fotos und Dokumente.
- Beende eine Sache, die seit Monaten liegt.
- Melde dich bei einem Menschen, den du aus den Augen verloren hast.

Einen Arzttermin, eine Bewerbung oder einen wichtigen Vertrag solltest du deswegen nicht verschieben. Und wenn etwas schiefgeht, darf es auch einfach der Dienstag gewesen sein.
''',
    category: 'astrology',
    type: 'article',
    tags: ['Merkur', 'rückläufig', 'Astrologie', 'Himmel'],
    createdAt: DateTime(2024, 2, 6),
  ),
  KnowledgeEntry(
    id: 'ene_020',
    world: 'energie',
    title: 'Die Rückkehr des Saturn',
    description:
        'Um das 29. Lebensjahr steht Saturn wieder dort, wo er bei deiner '
        'Geburt war. Viele erleben in dieser Zeit einen Umbruch.',
    fullContent: '''
Saturn braucht rund 29,4 Jahre für einen Weg um die Sonne. Kurz vor deinem 30. Geburtstag kommt er also wieder an die Stelle, an der er bei deiner Geburt stand. Astrologen nennen das Saturn-Rückkehr. Sie wiederholt sich gegen Ende 50 und, wenn es gut geht, noch einmal gegen Ende 80.

## Wofür Saturn steht
In der Antike war er der langsamste der sichtbaren Wanderer und galt als alter, strenger Mann. In der Astrologie gehört zu ihm alles, was Zeit braucht: Grenzen, Verantwortung, Prüfungen, Reife. Seine Rückkehr soll fragen: Passt das Leben, das du gebaut hast, wirklich zu dir?

## Die drei Übergänge
- **Mit etwa 27 bis 31:** Aus der Jugend wird Erwachsensein. Beruf, Beziehung, Wohnort und die Erwartungen der Eltern stehen auf dem Prüfstand.
- **Mit etwa 56 bis 60:** Die Kinder sind groß, die Rente rückt näher. Was soll bleiben, was darf gehen?
- **Mit etwa 85 bis 88:** Rückblick, Weitergabe, Frieden schließen.

## Liegt es am Planeten?
Dass um die 30 viel geschieht, stimmt unabhängig vom Himmel. In diesem Alter schließen viele ihre Ausbildung ab, trennen sich, heiraten oder bekommen Kinder. Dazu kommt die runde Zahl. Dass Saturn daran mitwirkt, hat niemand nachgewiesen. Aber das Bild hilft vielen, die Unruhe nicht als Scheitern zu verstehen, sondern als Übergang.

## Fragen für diese Zeit
- Was tue ich nur, weil es andere erwarten?
- Welche Verantwortung möchte ich wirklich tragen?
- Was würde ich in fünf Jahren bereuen, nicht begonnen zu haben?

Schreib die Antworten auf und lies sie nach einem Monat noch einmal. Es muss nicht alles auf einmal anders werden. Saturn ist schließlich der Langsame.

Wenn die Krise dich nicht schlafen lässt, du nur noch traurig bist oder an nichts mehr Freude hast, warte nicht ab, bis der Planet weiterzieht. Deine Hausärztin oder dein Hausarzt ist die richtige erste Adresse.
''',
    category: 'astrology',
    type: 'article',
    tags: ['Saturn', 'Lebensphasen', 'Astrologie', 'Umbruch'],
    createdAt: DateTime(2024, 2, 7),
  ),
  KnowledgeEntry(
    id: 'ene_021',
    world: 'energie',
    title: 'Synastrie: Zwei Horoskope nebeneinander',
    description:
        'Wie die Astrologie Beziehungen deutet, worauf sie schaut und warum '
        'das Ergebnis nie ein Urteil über eure Liebe sein sollte.',
    fullContent: '''
„Waage und Krebs passen nicht zusammen.“ Solche Sätze stehen in Zeitschriften. Ernsthafte Astrologen arbeiten anders. Sie legen zwei vollständige Geburtshoroskope übereinander und schauen, wie die Planeten der einen Person zu denen der anderen stehen. Das heißt Synastrie, aus dem Griechischen für „Sterne zusammen“.

## Worauf man schaut
- **Sonne und Mond:** Verstehen sich Wille und Gefühl? Steht ihre Sonne bei seinem Mond, gilt das als vertraut.
- **Venus und Mars:** Anziehung, Zärtlichkeit, Streit
- **Merkur:** Wie redet ihr miteinander?
- **Saturn:** Was hält euch zusammen, und wo fühlt sich einer gebremst?
- **Häuser:** In welchem Lebensbereich berührt dich der andere?

Harmonische Winkel gelten als leicht, gespannte als lebendig und anstrengend. Viele Astrologen finden, dass es beides braucht.

## Das gemeinsame Horoskop
Daneben gibt es das Composit. Dafür berechnet man aus beiden Karten die Mittelpunkte und erhält ein drittes Bild, das die Beziehung selbst beschreiben soll.

## Hat man das geprüft?
Wenn Tierkreiszeichen über die Liebe entscheiden würden, müsste man das an Ehen sehen. Forscher haben mehrfach Daten von vielen Paaren ausgewertet, um zu sehen, ob bestimmte Zeichen öfter heiraten oder zusammenbleiben. Ein verlässliches Muster hat sich nicht gezeigt. Viel mehr sagt aus, wie zwei Menschen streiten und sich wieder vertragen.

## Wofür es gut sein kann
Ein Partnerhoroskop gibt euch Wörter für Dinge, über die man sonst selten spricht. Setzt euch zusammen und lest euch die Sätze vor. Fragt bei jedem: Stimmt das für uns? Erzähl mir ein Beispiel. Das Gespräch danach ist meist wertvoller als die Deutung.

Nutze es nie, um jemanden festzulegen, und triff keine Entscheidung über eine Trennung nach Planeten. Umgekehrt gilt auch: Wenn dich jemand bedroht, schlägt oder kontrolliert, ist das kein Schicksalsaspekt. Das Hilfetelefon Gewalt gegen Frauen hilft unter 116 016 kostenlos und rund um die Uhr, das Hilfetelefon Gewalt an Männern unter 0800 1239900.
''',
    category: 'astrology',
    type: 'article',
    tags: ['Synastrie', 'Beziehung', 'Partnerschaft', 'Venus', 'Mars'],
    createdAt: DateTime(2024, 2, 8),
  ),
  KnowledgeEntry(
    id: 'ene_022',
    world: 'energie',
    title: 'Jyotish: Die Astrologie Indiens',
    description:
        '27 Mondhäuser, Lebensperioden von zusammen 120 Jahren und ein '
        'Tierkreis nach den Sternen. Warum du dort oft ein anderes Zeichen '
        'hast.',
    fullContent: '''
Jyotisha ist Sanskrit und hat mit Licht zu tun, mit dem der Sterne. Ursprünglich war es die Kunst, den richtigen Tag für ein Opfer zu bestimmen. Das Deuten von Geburtshoroskopen kam in den ersten Jahrhunderten nach Christus hinzu. Viele Begriffe und Rechenwege stammen dabei aus der griechischen Astrologie. Daraus entstand in Indien etwas Eigenes.

## Warum sich dein Zeichen verschiebt
Die westliche Astrologie beginnt den Tierkreis dort, wo die Sonne zum Frühlingsanfang steht. Die indische richtet ihn an den Fixsternen aus. Weil die Erdachse langsam taumelt, liegen beide inzwischen etwa 24 Grad auseinander. Wer im Westen ein früher Stier ist, ist in Indien meist noch Widder.

## Was anders ist
- **Der Mond ist wichtiger als die Sonne.** Fragt man dort nach deinem Zeichen, ist oft das Mondzeichen gemeint.
- **27 Nakshatras:** Der Himmel wird zusätzlich in Mondhäuser zu je 13 Grad und 20 Minuten geteilt. Jedes hat einen Stern, eine Gottheit und ein Tier.
- **Neun Planeten:** Neben Sonne, Mond und den fünf sichtbaren Planeten zählen Rahu und Ketu, die beiden Mondknoten.
- **Dashas:** Das Leben wird in Abschnitte geteilt, die je einem Planeten gehören. Die bekannteste Reihe umfasst zusammen 120 Jahre.

## Im Alltag Indiens
Viele Familien fragen einen Astrologen vor der Hochzeit, dem Hausbau oder dem Namen eines Kindes. 2001 erlaubte die Regierung Studiengänge dafür. Wissenschaftler protestierten, doch das oberste Gericht ließ sie 2004 zu. Der Astronom Jayant Narlikar prüfte mit Kollegen, ob Astrologen anhand von Horoskopen begabte Schulkinder von anderen unterscheiden können. Es gelang nicht besser als mit einer Münze.

## Mit Bedacht
Es gibt Horoskope, die als unheilvoll gelten, zum Beispiel wenn Mars ungünstig steht. In Indien belastet das manchmal Menschen bei der Partnersuche. Manche Berater im Netz nutzen solche Ängste und verkaufen teure Edelsteine oder Rituale. Lass dir keine Angst machen. Ein guter Astrologe beschreibt Möglichkeiten und verkauft dir keine Rettung.
''',
    category: 'astrology',
    type: 'article',
    tags: ['Jyotish', 'Indien', 'Nakshatra', 'Dasha', 'vedisch'],
    createdAt: DateTime(2024, 2, 9),
  ),
  KnowledgeEntry(
    id: 'ene_023',
    world: 'energie',
    title: 'Chiron: Der verwundete Heiler',
    description:
        'Ein Himmelskörper zwischen Saturn und Uranus, halb Asteroid, halb '
        'Komet. Benannt nach einem Kentauren, der andere heilte und sich '
        'selbst nicht.',
    fullContent: '''
In der griechischen Sage waren Kentauren, halb Mensch und halb Pferd, meist wilde Gesellen. Chiron war anders. Er war weise, kannte die Heilkräuter und unterrichtete Helden wie Achilles und Asklepios, den späteren Gott der Heilkunst. Dann traf ihn versehentlich ein vergifteter Pfeil des Herakles. Chiron war unsterblich und konnte an der Wunde nicht sterben, aber auch nicht genesen. Am Ende gab er seine Unsterblichkeit auf. Zeus setzte ihn als Sternbild an den Himmel.

## Der Himmelskörper
1977 entdeckte der Astronom Charles Kowal zwischen Saturn und Uranus ein kleines Objekt, das in keine Gruppe passte. Er gab ihm den Namen Chiron. Es wurde das erste einer neuen Klasse, der Zentauren. Chiron braucht etwa 50 Jahre für einen Umlauf. Nähert er sich der Sonne, bekommt er manchmal eine Hülle aus Gas und Staub wie ein Komet. In den letzten Jahren fand man sogar Hinweise auf Ringe.

## Was die Astrologie daraus machte
Schon bald nahmen Astrologen Chiron in ihre Karten auf. Er steht für eine alte Verletzung, die nie ganz verschwindet und gerade deshalb zur Stärke werden kann. Wer etwas selbst durchlitten hat, versteht andere oft besser.

Um das 50. Lebensjahr kehrt Chiron an seinen Platz bei der Geburt zurück. Das gilt als Zeit, in der man mit der eigenen Geschichte Frieden schließen kann.

## Ein Bild, kein Befund
Die Deutung ist keine 50 Jahre alt und stammt aus der Sage, nicht aus Beobachtung. Dennoch spricht das Bild vom verwundeten Heiler viele an. C. G. Jung schrieb darüber schon lange vor der Entdeckung: Nur der verwundete Arzt heile. Er dachte dabei an Therapeuten, die ihre eigenen Wunden kennen müssen.

## Fragen an dich
- Welche Erfahrung würdest du niemandem wünschen und hat dich trotzdem etwas gelehrt?
- Wem könntest du heute damit beistehen?
- Und wo brauchst du selbst noch jemanden, der hinschaut?

Auch der Heiler darf Hilfe annehmen. Wenn eine alte Verletzung deinen Alltag bestimmt, ist eine Psychotherapie ein guter Ort dafür. Unter der Nummer 116 117 bekommst du Termine für ein Erstgespräch.
''',
    category: 'astrology',
    type: 'article',
    tags: ['Chiron', 'Kentaur', 'Wunde', 'Heilung', 'Mythologie'],
    createdAt: DateTime(2024, 2, 10),
  ),
  KnowledgeEntry(
    id: 'ene_024',
    world: 'energie',
    title: 'Lilith: Der schwarze Mond',
    description:
        'Eine Dämonin, eine Frau, die nicht gehorchte, und ein leerer Punkt in '
        'der Bahn des Mondes. Wie aus Lilith ein Zeichen der Freiheit wurde.',
    fullContent: '''
Wer in einem Horoskop eine kleine schwarze Mondsichel mit Kreuz findet, hat Lilith vor sich. Dort steht allerdings kein Himmelskörper. Der Punkt markiert, wo der Mond auf seiner leicht ovalen Bahn am weitesten von der Erde entfernt ist.

## Woher die Figur kommt
Schon in Mesopotamien fürchtete man Geister mit ähnlichen Namen, die in der Nacht kamen. In der Bibel taucht das Wort genau einmal auf, beim Propheten Jesaja, in einer Aufzählung von Wesen, die in Ruinen wohnen. Viele Übersetzungen schreiben dort nur Nachtgespenst.

Die bekannteste Geschichte steht erst in einer Schrift aus dem frühen Mittelalter, dem Alphabet des Ben Sira. Danach war Lilith die erste Frau Adams, aus derselben Erde gemacht wie er. Sie wollte ihm nicht untertan sein, sprach den geheimen Namen Gottes aus und flog davon. Der Text ist wohl als Spott gemeint. Im Volksglauben galt sie danach als Gefahr für Neugeborene, und man hängte Schutzamulette auf.

## Von der Dämonin zum Vorbild
In den 1970er Jahren entdeckten Frauen sie neu: als eine, die ging, weil sie gleich sein wollte. In den USA wurde eine jüdische Frauenzeitschrift nach ihr benannt.

## Der schwarze Mond
1898 behauptete der Hamburger Georg Waltemath, er habe einen zweiten Mond der Erde gefunden. Fachleute konnten ihn nicht bestätigen. Der Astrologe Sepharial nannte ihn 1918 trotzdem Lilith. Später übertrug man den Namen auf den erdfernsten Punkt der Mondbahn. Dazu gibt es noch einen echten Asteroiden namens Lilith. Wundere dich also nicht, wenn verschiedene Programme unterschiedliche Stellen zeigen.

## Wie man sie deutet
Lilith steht für das, was du nicht verhandeln willst: Wut, Begehren, Unabhängigkeit, auch das Gefühl, ausgestoßen zu sein. Sie ist nicht nur ein Thema für Frauen.

Frag dich einmal: Wo sage ich Ja und meine Nein? Was hat man mir als Kind an mir verboten? Schreib es auf, ohne es schöner zu machen. Das ist die eigentliche Arbeit, und dafür brauchst du nicht einmal dein Horoskop.
''',
    category: 'astrology',
    type: 'article',
    tags: ['Lilith', 'schwarzer Mond', 'Mythologie', 'Weiblichkeit'],
    createdAt: DateTime(2024, 2, 11),
  ),
  KnowledgeEntry(
    id: 'ene_025',
    world: 'energie',
    title: 'Der Aszendent',
    description:
        'Das Zeichen, das bei deiner Geburt am Osthorizont aufstieg. Er soll '
        'zeigen, wie du auf andere wirkst und wie du Neues beginnst.',
    fullContent: '''
Während du geboren wurdest, drehte sich die Erde weiter. Im Osten stieg gerade ein Teil des Tierkreises über den Horizont. Dieser Punkt ist dein Aszendent, vom lateinischen Wort für aufsteigen. Er ist der Anfang des ersten Hauses und damit die Achse der ganzen Karte.

## Warum Minuten zählen
Im Lauf eines Tages gehen alle zwölf Zeichen einmal auf. Im Schnitt dauert jedes zwei Stunden. In unseren Breiten ist das sehr ungleich verteilt: Fische und Widder steigen schnell auf, Jungfrau und Waage brauchen fast drei Stunden. Deshalb gibt es in Deutschland viel mehr Menschen mit Aszendent Jungfrau als mit Aszendent Fische.

Du brauchst deine Geburtszeit, den Ort und die damals gültige Zeit. Achte auf die Sommerzeit. In Deutschland gibt es sie durchgehend seit 1980. Unser Horoskop rechnet das für dich mit ein.

## Was er bedeuten soll
Die Sonne gilt als dein Kern, der Aszendent als deine Haustür. Er beschreibt den ersten Eindruck, deine spontane Art und wie du an Neues herangehst.

- **Feuer, also Widder, Löwe, Schütze:** direkt, lebhaft, schnell dabei
- **Erde, also Stier, Jungfrau, Steinbock:** ruhig, prüfend, verlässlich
- **Luft, also Zwillinge, Waage, Wassermann:** gesprächig, freundlich, neugierig
- **Wasser, also Krebs, Skorpion, Fische:** vorsichtig, spürend, zurückhaltend

Manche sagen, mit zunehmendem Alter trete der Aszendent stärker hervor. Das ist eine Deutung und keine feste Regel.

## Erkennst du dich?
Beschreibungen dieser Art passen oft auf viele Menschen. Der Psychologe Bertram Forer gab Ende der 1940er Jahre allen seinen Studierenden denselben Text über ihren Charakter. Fast alle fanden ihn sehr treffend. Das ist keine Schande, so liest unser Kopf.

Mach die Probe: Lies auch die Beschreibung eines Zeichens, das du nicht hast. Was trifft besser? Und bitte einen Freund, dich in drei Wörtern zu beschreiben, so wie du beim ersten Treffen gewirkt hast. Diese drei Wörter sind vielleicht die ehrlichste Auskunft über deine Haustür.
''',
    category: 'astrology',
    type: 'article',
    tags: ['Aszendent', 'Horoskop', 'Geburtszeit', 'Tierkreis'],
    createdAt: DateTime(2024, 2, 12),
  ),
  KnowledgeEntry(
    id: 'ene_026',
    world: 'energie',
    title: 'Die Mondknoten: Rahu und Ketu',
    description:
        'Zwei unsichtbare Punkte, an denen Finsternisse entstehen. In Indien '
        'ist daraus ein Dämon geworden, im Westen ein Kompass fürs Leben.',
    fullContent: '''
Die Bahn des Mondes ist gegen die Bahn der Erde um gut fünf Grad gekippt. Deshalb ist nicht jeden Monat eine Finsternis. Die beiden Ebenen schneiden sich in zwei Punkten, den Mondknoten. Nur wenn Neumond oder Vollmond nahe an einem Knoten geschieht, können sich Sonne, Erde und Mond verdecken.

Die Knoten wandern langsam rückwärts durch den Tierkreis. Für eine Runde brauchen sie 18,6 Jahre. Auch das Meer kennt diesen Rhythmus: Ebbe und Flut fallen über die Jahre etwas stärker und wieder schwächer aus.

## Der Dämon ohne Körper
In Indien erzählt man, dass ein Dämon heimlich vom Trank der Unsterblichkeit kostete. Sonne und Mond verrieten ihn. Vishnu schlug ihm den Kopf ab, doch er war schon unsterblich. Der Kopf heißt Rahu, der Rest Ketu. Aus Rache verschluckt Rahu seitdem manchmal die Sonne oder den Mond. Weil er keinen Körper hat, kommen sie gleich wieder heraus. Auch in Europa sprach man vom Kopf und Schwanz eines Drachen.

## Was die Astrologie daraus liest
- **Der Südknoten** steht für Vertrautes. Das kannst du schon, dort ruhst du dich aus, manchmal zu lange.
- **Der Nordknoten** liegt genau gegenüber. Er zeigt auf das Ungewohnte, an dem du wachsen kannst.

Manche verbinden das mit früheren Leben und nennen es Karma. Andere lesen es schlichter als Spannung zwischen Gewohnheit und Aufbruch. Liegt der Nordknoten etwa im Zeichen Waage, der Südknoten im Widder, hieße das: Du kannst dich gut allein durchsetzen. Lerne, gemeinsam zu entscheiden.

Im Alter von etwa 18 bis 19, 37, 56 und 74 Jahren kehren die Knoten an ihren Platz bei der Geburt zurück. Viele Astrologen achten dann auf neue Richtungen.

## Für dich
Beweisen lässt sich ein vorgezeichneter Weg nicht. Die Frage dahinter ist trotzdem gut. Schreib zwei Spalten: links, was dir leichtfällt und dich nicht mehr weiterbringt. Rechts, was dir Angst macht und dich doch anzieht. Such dir aus der rechten Spalte den kleinsten Schritt aus und geh ihn in dieser Woche.
''',
    category: 'astrology',
    type: 'article',
    tags: ['Mondknoten', 'Rahu', 'Ketu', 'Finsternis', 'Lebensweg'],
    createdAt: DateTime(2024, 2, 13),
  ),
  KnowledgeEntry(
    id: 'ene_027',
    world: 'energie',
    title: 'Finsternisse: Wenn Sonne und Mond verschwinden',
    description:
        'Wie sie entstehen, warum unsere Vorfahren sich fürchteten und wann du '
        'die nächste große erleben kannst.',
    fullContent: '''
Mitten am Tag wird es dunkel, die Vögel verstummen, und um eine schwarze Scheibe leuchtet ein Strahlenkranz. Wer eine totale Sonnenfinsternis erlebt hat, vergisst sie nicht.

## Wie sie entstehen
Bei einer Sonnenfinsternis schiebt sich der Neumond vor die Sonne. Das klappt nur, weil der Mond zwar etwa 400-mal kleiner ist, aber auch 400-mal näher. Bei einer Mondfinsternis wandert der Vollmond durch den Schatten der Erde und wird kupferrot, weil unsere Lufthülle etwas rotes Licht zu ihm lenkt.

Etwa alle sechs Monate gibt es eine Zeit von rund 35 Tagen, in der Sonne, Erde und Mond passend stehen. Darum treten Finsternisse meist zu zweit im Abstand von zwei Wochen auf.

## Furcht und Wissen
In China sagte man, ein Drache fresse die Sonne, und schlug Lärm. In Babylon setzte man bei drohender Gefahr einen Ersatzkönig auf den Thron, um den echten zu schützen. Zugleich erkannten Gelehrte dort, dass sich Finsternisse nach gut 18 Jahren ähnlich wiederholen.

## Was die Astrologie sagt
Sonnenfinsternisse gelten als besonders starke Neumonde: Es beginnt etwas, manchmal nicht ganz freiwillig. Mondfinsternisse stehen für ein Ende oder eine Klärung. Fällt eine genau auf einen Punkt deines Horoskops, soll das Thema ein halbes Jahr nachklingen. Einen Nachweis dafür gibt es nicht. Auch Erdbeben lassen sich damit nicht vorhersagen.

## Die nächste Gelegenheit
Am 12. August 2026 zog der Schatten über Grönland, Island und Spanien. Am 2. August 2027 folgt eine der längsten totalen Finsternisse des Jahrhunderts. In Ägypten bleibt es über sechs Minuten dunkel. Auch der Süden Spaniens und Nordafrika liegen im Kernschatten. In Deutschland sieht man sie teilweise.

## Schütze deine Augen
Schau nie ohne eine geprüfte Finsternisbrille mit der Norm ISO 12312-2 in die Sonne, auch nicht kurz und nicht durch Wolken. Sonnenbrillen, Folien oder alte CDs schützen nicht. Durch Fernglas oder Kamera darfst du nur mit einem passenden Filter vor der Linse schauen. Eine Mondfinsternis kannst du ohne jeden Schutz genießen.
''',
    category: 'astrology',
    type: 'article',
    tags: ['Finsternis', 'Sonnenfinsternis', 'Mondfinsternis', '2027'],
    createdAt: DateTime(2024, 2, 14),
  ),
  KnowledgeEntry(
    id: 'ene_028',
    world: 'energie',
    title: 'Progressionen: Das Horoskop wächst mit',
    description:
        'Ein Tag nach der Geburt steht für ein Lebensjahr. Wie diese alte '
        'Rechenart funktioniert und was sie dir zeigen soll.',
    fullContent: '''
Dein Geburtshoroskop bleibt ein Leben lang gleich. Aber du veränderst dich. Darum lassen Astrologen die Karte symbolisch weiterlaufen. Die bekannteste Art heißt Sekundärprogression, und ihre Regel ist einfach: Ein Tag nach deiner Geburt entspricht einem Lebensjahr.

## Ein Beispiel
Du bist 40 Jahre alt. Dann schaut man, wo die Planeten am 40. Tag nach deiner Geburt standen. Diese Stellungen legt man über das Geburtshoroskop. Es geht also nicht um den Himmel von heute. Das unterscheidet die Progression vom Transit.

Den Schlüssel „ein Tag für ein Jahr“ kennt man auch aus der Bibel, etwa beim Propheten Hesekiel. Dort steht ein Tag für ein Jahr der Schuld.

## Was sich bewegt
- **Die Sonne** rückt etwa ein Grad im Jahr vor. Nach höchstens 30 Jahren wechselt sie in das nächste Zeichen. Viele deuten das als stillen Wandel im Wesen.
- **Der Mond** braucht rund 27 Jahre für eine Runde und bleibt etwa zweieinhalb Jahre in jedem Zeichen. Er soll zeigen, welche Stimmung eine Lebensphase trägt.
- **Merkur, Venus und Mars** kommen nur ein Stück voran. Wechselt einer die Richtung, gilt das als besonderes Jahr.
- **Die langsamen Planeten** bewegen sich kaum.

Aus Sonne und Mond ergibt sich ein innerer Mondmonat von etwa 30 Jahren. Er beginnt mit einem symbolischen Neumond, der für einen Neuanfang steht, und hat etwa 15 Jahre später seinen Vollmond, die Zeit der Ernte.

## Was davon zu halten ist
Hier geschieht am Himmel nichts. Es ist eine reine Rechnung mit Symbolen. Geprüft ist ihre Aussagekraft nicht. Wer damit arbeitet, schätzt den langen Atem: Progressionen sprechen von Jahren und nicht vom nächsten Dienstag.

## Probier es ohne Rechnung
Zeichne eine Linie für dein Leben und teile sie in Abschnitte von etwa sieben Jahren. Gib jedem einen Titel, so als wäre es ein Kapitel. Welche Stimmung hatte es? Was begann, was endete? Überlege zum Schluss, welchen Titel das Kapitel bekommt, in dem du gerade steckst. Genau darum geht es bei Progressionen: das Leben als etwas zu sehen, das sich entfaltet.
''',
    category: 'astrology',
    type: 'article',
    tags: ['Progression', 'Astrologie', 'Mond', 'Entwicklung'],
    createdAt: DateTime(2024, 2, 15),
  ),
  KnowledgeEntry(
    id: 'ene_029',
    world: 'energie',
    title: 'Transite: Der Himmel von heute',
    description:
        'Was geschieht, wenn ein Planet über einen Punkt deines '
        'Geburtshoroskops zieht, und wie man Vorhersagen gelassen liest.',
    fullContent: '''
Die Planeten wandern weiter, nachdem du geboren bist. Steht einer heute an einer Stelle, die in deinem Geburtshoroskop wichtig ist, nennt man das einen Transit. So entstehen die meisten persönlichen Vorhersagen.

## Die wichtigsten Winkel
- **Konjunktion, 0 Grad:** Zwei Kräfte verbinden sich.
- **Sextil, 60 Grad:** Eine Gelegenheit, die man ergreifen muss.
- **Quadrat, 90 Grad:** Reibung, die zum Handeln drängt.
- **Trigon, 120 Grad:** Es fließt, manchmal so leicht, dass man es nicht merkt.
- **Opposition, 180 Grad:** Zwei Seiten, zwischen denen du vermitteln musst.

Ganz genau muss der Winkel nicht sein. Bei Transiten rechnet man meist mit etwa einem Grad Abweichung.

## Wie lange es dauert
Der Mond ist in Stunden vorbei, Sonne, Merkur und Venus brauchen einige Tage. Saturn kann ein Thema über Monate begleiten. Bei Uranus, Neptun und Pluto spricht man von ein bis zwei Jahren, weil sie langsam sind und mehrmals über dieselbe Stelle laufen.

Um das 42. Jahr steht Uranus seinem Platz bei der Geburt gegenüber. Astrologen bringen damit die Unruhe der Lebensmitte in Verbindung.

## Warum Zeitungshoroskope etwas anderes sind
Sie kennen nur dein Sonnenzeichen und gelten für ein Zwölftel der Menschheit. Diese Form kam in den 1930er Jahren in britischen Zeitungen auf. Mit einem persönlichen Transit hat sie wenig zu tun.

## Vorhersage und Freiheit
Versuche, aus Horoskopen Ereignisse vorherzusagen, sind in Prüfungen nicht besser ausgefallen als Raten. Viele Astrologen sagen heute selbst, dass ein Transit ein Thema beschreibt und kein Ereignis. Das ist ein wichtiger Unterschied. Wer dir den Tag eines Unfalls oder einer Krankheit nennt, macht dir Angst, ohne dass er es wissen kann.

## So liest du sie gut
Schau dir in der App an, was gerade läuft, und übersetze es in eine Frage. Aus „Saturn im Quadrat zur Sonne“ wird: Wo bin ich gerade müde, weil ich zu viel trage? Beantworte sie für dich. Leg dann das Horoskop weg und entscheide mit deinem eigenen Kopf.
''',
    category: 'astrology',
    type: 'article',
    tags: ['Transite', 'Aspekte', 'Astrologie', 'Vorhersage'],
    createdAt: DateTime(2024, 2, 16),
  ),
  KnowledgeEntry(
    id: 'ene_030',
    world: 'energie',
    title: 'Die Asteroidengöttinnen: Ceres, Pallas, Juno, Vesta',
    description:
        'Lange fehlten im Horoskop die Frauen. 1973 kamen vier kleine '
        'Himmelskörper mit großen Namen hinzu.',
    fullContent: '''
Am 1. Januar 1801 fand der Priester Giuseppe Piazzi in Palermo einen neuen Wandelstern zwischen Mars und Jupiter. Er nannte ihn Ceres. Bis 1807 folgten Pallas, Juno und Vesta. Ein halbes Jahrhundert lang standen sie in Büchern als Planeten. Dann fand man immer mehr davon, und sie wurden zu Asteroiden. Ceres gilt seit 2006 als Zwergplanet. Die Raumsonde Dawn hat Vesta und Ceres aus der Nähe fotografiert.

## Wie sie ins Horoskop kamen
In der klassischen Astrologie sind nur Mond und Venus weiblich. 1973 gab die Astrologin Eleanor Bach Tabellen mit den Stellungen der vier heraus. Demetra George machte sie 1986 mit ihrem Buch über die Asteroidengöttinnen bekannt. Das war die Zeit der Frauenbewegung, und man suchte Bilder jenseits von Mutter und Geliebter.

## Die vier
- **Ceres**, griechisch Demeter: Göttin des Getreides, die um ihre geraubte Tochter trauerte und die Erde verdorren ließ. Thema: nähren, umsorgen, loslassen. Von ihr kommt das Wort Zerealien.
- **Pallas Athene**: Göttin der Weisheit, aus dem Kopf des Zeus geboren. Thema: Strategie, Muster erkennen, Gerechtigkeit.
- **Juno**, griechisch Hera: die Göttin der Ehe, oft betrogen und nie gegangen. Thema: Bindung auf Augenhöhe und was man dafür braucht.
- **Vesta**, griechisch Hestia: Hüterin des Herdfeuers. In Rom bewachten Priesterinnen ihre Flamme. Thema: Hingabe an eine Sache, Sammlung, Alleinsein.

## Wie man sie benutzt
Viele Astrologen beachten sie nur, wenn sie ganz nahe an Sonne, Mond oder Aszendent stehen. Andere lassen sie weg. Heute sind mehr als eine Million Asteroiden bekannt. Manche tragen Namen wie Beatles oder Zappa, und irgendeiner steht immer passend. Daran merkst du, dass die Bedeutung aus der Sage kommt und nicht vom Gestein.

## Deine Göttin
Welche der vier Geschichten berührt dich gerade am meisten? Die trauernde Mutter, die kluge Beraterin, die Partnerin oder die Hüterin des Feuers? Lies die Sage in Ruhe nach. Schreib dann auf, was diese Figur dir heute raten würde. Das geht unabhängig davon, ob du eine Frau oder ein Mann bist.
''',
    category: 'astrology',
    type: 'article',
    tags: ['Asteroiden', 'Ceres', 'Pallas', 'Juno', 'Vesta'],
    createdAt: DateTime(2024, 2, 17),
  ),
  KnowledgeEntry(
    id: 'ene_031',
    world: 'energie',
    title: 'Pranayama: Die Kunst des Atmens',
    description:
        'Der Atem ist die einzige Verbindung zum Nervensystem, die du '
        'jederzeit bewusst lenken kannst. Vier sanfte Übungen und die Grenzen.',
    fullContent: '''
Prana heißt auf Sanskrit Atem und zugleich Lebenskraft. Das Wort Pranayama verbindet es mit „ausdehnen“ oder „zügeln“. In den Yoga-Sutras des Patanjali ist es die vierte von acht Stufen. Erst der ruhige Sitz, dann der Atem, danach die Meditation.

## Was im Körper geschieht
Atmest du langsam aus, schlägt dein Herz ein wenig langsamer. Der Nerv, der Körper und Gehirn auf Ruhe stellt, wird dabei angeregt. Etwa sechs Atemzüge in der Minute gelten als besonders günstig. Das passiert auch beim Singen und beim Sprechen von Gebeten.

## Vier sanfte Übungen
- **Verlängertes Ausatmen:** Vier Takte ein, sechs Takte aus, fünf Minuten lang. Gut vor dem Schlafen.
- **Wechselatmung, Nadi Shodhana:** Verschließe mit dem Daumen das rechte Nasenloch und atme links ein. Verschließe dann links und atme rechts aus. Rechts ein, links aus. Das ist eine Runde. Beginne mit fünf Runden.
- **Bienenatmung, Bhramari:** Atme durch die Nase ein und summe beim Ausatmen wie eine Biene. Spüre, wo es vibriert.
- **Meeresrauschen, Ujjayi:** Verenge die Kehle ein wenig, als wolltest du eine Scheibe anhauchen, aber mit geschlossenem Mund. Es klingt wie ferne Wellen.

## Die kräftigen Übungen
Kapalabhati und Bhastrika arbeiten mit schnellen Stößen. Dazu kommt in manchen Schulen langes Anhalten der Luft. Das sollte man bei einem erfahrenen Menschen lernen. Als Forscher Berichte über Verletzungen beim Yoga sammelten, gehörten kräftige Atemübungen zusammen mit Kopfstand und Lotossitz zu den häufigsten Auslösern.

Verzichte auf schnelles Atmen und Anhalten, wenn du schwanger bist oder eine Herzkrankheit, hohen Blutdruck, Epilepsie, ein Glaukom oder schweres Asthma hast. Frag im Zweifel ärztlich nach.

## Die wichtigste Regel
Der Atem darf sich nie gehetzt anfühlen. Wird dir schwindlig oder eng, hör auf und atme normal. Die alte Hatha Yoga Pradipika vergleicht den Atem mit einem wilden Tier, das man langsam zähmt. Wer es eilig hat, den verletzt es. Fünf ruhige Minuten am Tag sind ein sehr guter Anfang.
''',
    category: 'energyWork',
    type: 'practice',
    tags: ['Pranayama', 'Atem', 'Yoga', 'Prana'],
    createdAt: DateTime(2024, 2, 18),
  ),
  KnowledgeEntry(
    id: 'ene_032',
    world: 'energie',
    title: 'Qigong: Langsame Kraft aus China',
    description:
        'Sanfte Bewegung, Atem und Vorstellung in einem. Die Übungen sind alt, '
        'der Name ist jung. Mit einer kleinen Übungsreihe für zu Hause.',
    fullContent: '''
1973 öffneten Archäologen in Mawangdui ein Grab aus dem Jahr 168 vor Christus. Darin lag ein bemaltes Seidentuch mit 44 Figuren, die sich strecken, beugen und atmen. Es ist die älteste bekannte Übungstafel der Welt. Solche Übungen hießen Daoyin, führen und dehnen.

Das Wort Qigong, etwa „Arbeit mit dem Qi“, wurde erst um 1950 zum gemeinsamen Namen. Die junge Volksrepublik wollte alte Verfahren ohne Religion für die Gesundheit nutzen. In den 1980er Jahren übten Millionen in den Parks. Später griff der Staat hart ein. Die Bewegung Falun Gong wird seit 1999 in China verfolgt.

## Was ist Qi?
Wörtlich heißt es Dampf, Luft, Atem. Es meint alles, was lebt und sich bewegt. Als Stoff oder Strahlung hat es niemand gemessen. Übende beschreiben damit Wärme, Kribbeln und das Gefühl, dass sich der Körper als Ganzes bewegt.

## Eine kleine Reihe
Die „Acht Brokate“, Baduanjin, sind eine der beliebtesten Folgen. Hier drei einfache Bewegungen:

- **Stehen wie ein Baum:** Füße hüftbreit, Knie weich, Arme rund vor der Brust, als hieltest du einen großen Ball. Eine bis drei Minuten.
- **Den Himmel stützen:** Verschränke die Finger, drehe die Handflächen nach oben und strecke dich beim Einatmen. Beim Ausatmen sinken die Arme zur Seite. Achtmal.
- **Den Bogen spannen:** Breiter Stand. Eine Hand streckt sich zur Seite, die andere zieht eine Sehne zurück. Schau der gestreckten Hand nach. Viermal je Seite.

Beende die Übung, indem du beide Hände auf den Unterbauch legst und ein paar Atemzüge still stehst.

## Was gesichert ist
Studien deuten auf Verbesserungen bei Beweglichkeit und Gleichgewicht hin, auch bei Parkinson. Beim Blutdruck sind die Daten noch schwach. Viele Untersuchungen sind klein. Die US-Gesundheitsbehörde hält Qigong für sicher, wenn man sich nicht überfordert.

Es ersetzt keine Behandlung. Wer verspricht, mit Qi Krebs zu heilen, verspricht zu viel. Als tägliche Bewegung, die fast jeder kann, auch im Sitzen, ist es aber kaum zu übertreffen. Viele Krankenkassen bezuschussen Kurse.
''',
    category: 'energyWork',
    type: 'practice',
    tags: ['Qigong', 'China', 'Bewegung', 'Baduanjin', 'Qi'],
    createdAt: DateTime(2024, 2, 19),
  ),
  KnowledgeEntry(
    id: 'ene_033',
    world: 'energie',
    title: 'Tai Chi: Meditation in Bewegung',
    description:
        'Eine Kampfkunst, die so langsam geübt wird, dass sie beruhigt. '
        'Besonders gut ist sie für das Gleichgewicht, bis ins hohe Alter.',
    fullContent: '''
In chinesischen Parks bewegen sich morgens Menschen wie unter Wasser. Was so friedlich aussieht, ist eine Kampfkunst. Taijiquan heißt etwa „Faust des höchsten Letzten“. Gemeint ist das Zusammenspiel von Yin und Yang, sichtbar in jedem Schritt: voll und leer, steigen und sinken.

## Legende und Geschichte
Erzählt wird vom Mönch Zhang Sanfeng, der einen Kranich mit einer Schlange kämpfen sah und begriff, dass Weiches Hartes besiegt. Für diesen Ursprung gibt es keine alten Belege. Sicher greifbar wird die Kunst im 17. Jahrhundert in Chenjiagou, dem Dorf der Familie Chen. Yang Luchan lernte dort im 19. Jahrhundert und brachte sie nach Peking. Aus seiner Linie stammt der heute häufigste Stil. 1956 stellten Lehrer in China eine kurze Form mit 24 Bildern zusammen, die jeder lernen kann.

## Die Grundsätze
- Der Kopf ist aufgerichtet, die Schultern sinken.
- Das Gewicht ruht immer klar auf einem Bein, bevor das andere sich hebt.
- Die Bewegung beginnt in der Mitte, nicht in den Armen.
- Es gibt keine Pause. Ein Bild fließt in das nächste.
- Man bleibt weich, auch unter Druck. Geübt wird das zu zweit, beim „Händeschieben“.

## Eine erste Übung
Stell dich hüftbreit hin. Verlagere das Gewicht ganz langsam auf das linke Bein, bis das rechte leer ist. Heb die rechte Ferse an und setz sie wieder ab. Dann zur anderen Seite. Zehnmal, so langsam wie möglich, am Anfang mit einer Stuhllehne in Reichweite. Du merkst schnell, wie viel Arbeit darin steckt.

## Was es dem Körper bringt
Hier ist die Forschung ermutigend. Auswertungen zeigen, dass Tai Chi bei älteren Menschen wahrscheinlich Stürze verringert. Bei Parkinson kann es Gleichgewicht und Beweglichkeit verbessern, bei Arthrose im Knie die Schmerzen lindern. Es ist sicher, kostet wenig und braucht keine Geräte. Bei Schwindel, frischen Brüchen oder starker Osteoporose sprich vorher mit deiner Ärztin oder deinem Arzt.

Such dir eine Gruppe. Volkshochschulen und Vereine bieten Kurse an, und viele Krankenkassen zahlen etwas dazu. Aus Büchern lernt man die Formen nur schwer. Man muss sie sehen und viele Male mitgehen, bis der Körper sie von allein kann.
''',
    category: 'energyWork',
    type: 'practice',
    tags: ['Tai Chi', 'Taijiquan', 'China', 'Gleichgewicht', 'Kampfkunst'],
    createdAt: DateTime(2024, 2, 20),
  ),
  KnowledgeEntry(
    id: 'ene_034',
    world: 'energie',
    title: 'EFT: Klopfen gegen schwere Gefühle',
    description:
        'Mit den Fingern auf bestimmte Punkte klopfen und dabei aussprechen, '
        'was belastet. Was dahintersteckt und wie es geht.',
    fullContent: '''
In den 1980er Jahren entwickelte der amerikanische Psychologe Roger Callahan ein Verfahren, bei dem man gegen Ängste auf bestimmte Stellen des Körpers klopft. 1985 versprach er in einem Buch Hilfe gegen Phobien in fünf Minuten. Gary Craig vereinfachte die Methode in den 1990er Jahren zu EFT. Die Abkürzung steht für Techniken der emotionalen Freiheit.

## So geht es
- Wähle eine Sache, die dich gerade belastet, und gib ihr eine Zahl von null bis zehn.
- Klopfe mit zwei Fingern sanft auf die Handkante und sage dreimal: „Auch wenn ich diese Angst habe, nehme ich mich an, wie ich bin.“
- Klopfe dann je etwa siebenmal auf: den Anfang der Augenbraue, neben das Auge, unter das Auge, unter die Nase, auf das Kinn, unter das Schlüsselbein, seitlich unter den Arm und auf den Scheitel. Sprich dabei kurz aus, worum es geht.
- Atme durch und schau auf deine Zahl. Wiederhole es, wenn du magst.

## Was wirkt daran?
Craig erklärt es mit gestörter Energie in den Leitbahnen der chinesischen Medizin. Dafür gibt es keinen Nachweis. In Studien ging es Menschen nach EFT oft besser als ohne Behandlung. Spannend ist eine andere Frage: Sind die Punkte wichtig? Kritische Auswertungen kommen zu dem Schluss, dass EFT nicht mehr bewirkt als ein Scheinverfahren oder die bekannten psychologischen Schritte, die darin stecken.

Die Wirkung kommt also wohl aus etwas anderem. Du benennst deine Angst, bleibst bei ihr und beruhigst gleichzeitig den Körper. Das kennt man auch aus der Verhaltenstherapie. Dazu kommen Ablenkung, Rhythmus und langsames Atmen.

## Wann es reicht und wann nicht
Für Lampenfieber, Ärger oder Nervosität vor der Prüfung kannst du es gefahrlos ausprobieren. Bei einem Trauma, bei Panikattacken oder Depressionen solltest du es nicht allein machen. Das Hochholen schlimmer Erinnerungen ohne Begleitung kann überwältigen. Dann gehört es in eine Psychotherapie. Unter der Nummer 116 117 bekommst du Termine.

Sei vorsichtig bei Anbietern, die schnelle Heilung von Krankheiten versprechen. Eine kleine Geste, die dich im Moment zu dir zurückbringt, ist schon viel wert. Mehr muss sie nicht können.
''',
    category: 'energyWork',
    type: 'practice',
    tags: ['EFT', 'Klopfen', 'Angst', 'Stress', 'Akupressur'],
    createdAt: DateTime(2024, 2, 21),
  ),
  KnowledgeEntry(
    id: 'ene_035',
    world: 'energie',
    title: 'Barfuß auf der Erde: Erdung',
    description:
        'Barfuß über eine Wiese gehen tut gut. Was es mit dem Earthing auf '
        'sich hat und warum du dafür nichts kaufen musst.',
    fullContent: '''
Wann hast du zuletzt Gras unter den Füßen gespürt? Unsere Vorfahren gingen die meiste Zeit barfuß oder in dünnen Sohlen. Heute trennt uns fast immer Gummi vom Boden.

## Zwei Bedeutungen
Mit Erdung meinen manche etwas Seelisches: aus dem Kopf herauskommen, sich im Körper spüren, den Boden unter sich wahrnehmen. Andere meinen es elektrisch. Sie sagen, die Erde gebe Elektronen an den Körper ab, und diese wirkten gegen Entzündungen. Diese Idee verbreitete sich ab Ende der 1990er Jahre unter dem Namen Earthing.

## Was man darüber weiß
Elektrisch stimmt der erste Teil. Wenn du barfuß auf feuchtem Boden stehst, gleicht sich die Spannung zwischen dir und der Erde aus. Ob das gesund macht, ist offen. Es gibt kleine Studien, in denen Menschen nach dem Erden besser schliefen oder weniger Schmerzen angaben. Mehrere der Autoren arbeiteten für Firmen, die Erdungsprodukte verkaufen. Unabhängige und größere Untersuchungen fehlen.

Viel besser erforscht ist der Aufenthalt in der Natur. Wer regelmäßig ins Grüne geht, fühlt sich meist ruhiger und bewegt sich mehr. In Japan heißt das Waldbaden.

## Erdungsmatten
Im Handel gibt es Matten und Bettlaken, die man an die Steckdose oder Heizung anschließt. Du brauchst sie nicht. Bei einer fehlerhaften Hausinstallation kann so ein Anschluss sogar gefährlich werden. Eine Wiese kostet nichts.

## So übst du es
- Such dir einen Platz ohne Scherben und zieh Schuhe und Socken aus.
- Bleib eine Minute stehen. Ist der Boden kühl, feucht, stachelig, weich?
- Verlagere das Gewicht nach vorn, nach hinten und zu den Seiten, bis du deine Mitte findest.
- Geh langsam zehn Schritte. Atme dabei aus, als liefe alles Schwere durch die Füße ab.

Im Winter geht es auch drinnen: Stell die Füße fest auf den Boden und drücke sie zehn Sekunden hinein. Das hilft, wenn du nervös bist.

## Worauf du achten solltest
Wer Diabetes hat und in den Füßen wenig spürt, sollte nicht barfuß gehen, weil kleine Wunden unbemerkt bleiben. Sieh danach nach Zecken. Und prüfe, ob dein Schutz gegen Tetanus noch besteht.
''',
    category: 'energyWork',
    type: 'practice',
    tags: ['Erdung', 'Earthing', 'barfuß', 'Natur', 'Waldbaden'],
    createdAt: DateTime(2024, 2, 22),
  ),
  KnowledgeEntry(
    id: 'ene_036',
    world: 'energie',
    title: 'Kriya Yoga: Der Weg von Yogananda',
    description:
        'Ein Buch machte diese Meditation weltberühmt. Wer die Lehrer waren, '
        'was sie weitergeben und was jeder ohne Einweihung üben kann.',
    fullContent: '''
1946 erschien in New York die „Autobiografie eines Yogi“. Paramahansa Yogananda erzählt darin von seiner Kindheit in Indien, von Heiligen, die nicht essen, und von seinem strengen Lehrer Sri Yukteswar. Das Buch wurde in mehr als 50 Sprachen übersetzt und öffnete vielen Menschen im Westen die Tür zum Yoga. Steve Jobs soll es immer wieder gelesen haben.

## Die Kette der Lehrer
Am Anfang steht eine Begegnung. 1861 traf der Beamte Lahiri Mahasaya nach seiner Schilderung im Himalaja einen Meister, der nie alterte: Babaji. Von ihm habe er die Übung empfangen, die er Kriya Yoga nannte. Er lehrte sie auch Menschen mit Familie und Beruf, unabhängig von der Kaste. Das war damals ungewöhnlich. Über Yukteswar kam sie zu Yogananda, der 1920 nach Boston reiste und in Kalifornien eine Gemeinschaft aufbaute. Ob Babaji gelebt hat, lässt sich nicht prüfen. Alles, was man von ihm weiß, stammt aus diesem Kreis.

## Was geübt wird
Kriya heißt Handlung. Man sitzt aufrecht, atmet langsam und lenkt die Aufmerksamkeit dabei die Wirbelsäule hinauf und hinab, an den Chakren entlang. Dazu kommen Mantra und Handhaltungen. Die genaue Technik wird nur bei einer Einweihung weitergegeben. Die Schulen bitten darum, sie nicht zu veröffentlichen, deshalb beschreiben wir sie hier auch nicht.

Yogananda schrieb, eine einzige Runde bringe so viel wie ein Jahr natürlicher Entwicklung. Das ist eine Aussage seines Glaubens. Messen lässt sie sich nicht.

## Was du ohne Einweihung tun kannst
- Setz dich aufrecht hin, schließe die Augen und richte den Blick sanft zur Stirnmitte.
- Beobachte den Atem, ohne ihn zu verändern. Denke beim Einatmen „Hong“ und beim Ausatmen „So“. Auch diese Übung hat Yogananda gelehrt.
- Bleib zum Schluss einige Minuten in der Stille sitzen. Für ihn war das der wichtigste Teil.

## Beim Suchen einer Gruppe
Es gibt heute mehrere Linien, die sich auf dieselben Lehrer berufen. Achte darauf, ob du Fragen stellen darfst, ob die Kosten offen genannt werden und ob du jederzeit gehen kannst. Die Originalausgabe der Autobiografie von 1946 kannst du auf Englisch frei lesen. Der Link steht unten.
''',
    category: 'energyWork',
    type: 'practice',
    tags: ['Kriya Yoga', 'Yogananda', 'Babaji', 'Meditation', 'Autobiografie'],
    createdAt: DateTime(2024, 2, 23),
  ),
  KnowledgeEntry(
    id: 'ene_037',
    world: 'energie',
    title: 'Klang: Schalen, 432 Hertz und Solfeggio',
    description:
        'Klang kann Sand zu Mustern ordnen und Menschen beruhigen. Was an 432 '
        'Hertz und den Solfeggio-Tönen wahr ist und was später dazukam.',
    fullContent: '''
1787 veröffentlichte der Physiker Ernst Chladni ein Buch, das Europa staunen ließ. Er streute Sand auf eine Metallplatte und strich mit dem Geigenbogen am Rand entlang. Der Sand sprang dorthin, wo die Platte still blieb, und bildete Sterne und Gitter. Sogar Napoleon ließ sich das zeigen. Klang formt also wirklich Stoff, wenn der schwingt.

## Wie hoch ist ein A?
Musiker müssen sich auf eine Tonhöhe einigen. Früher stimmte jede Stadt anders, mal tiefer, mal höher. Frankreich legte das A 1859 auf 435 Schwingungen fest. 1939 einigte sich eine Konferenz in London auf 440 Hertz. Viele deutsche Orchester spielen heute noch etwas höher, bei 443.

Im Netz heißt es oft, die Nationalsozialisten hätten 440 Hertz eingeführt, um Menschen krank zu machen, und 432 sei die Stimmung der Natur. Dafür gibt es keine Quelle. Die 440 wurde schon 1834 in Stuttgart vorgeschlagen und war in den USA vor dem Krieg üblich. Außerdem ist ein Hertz eine Schwingung pro Sekunde, und die Sekunde ist eine Festlegung von Menschen. Wenn dir Musik in 432 Hertz besser gefällt, ist das Grund genug, sie zu hören. Sie klingt ein wenig tiefer und dadurch für viele weicher.

## Die Solfeggio-Töne
Die Reihe 396, 417, 528, 639, 741 und 852 Hertz soll aus alten Mönchsgesängen stammen. Das lässt sich nicht zeigen. Im Mittelalter konnte man keine Hertz messen. Die Zahlen veröffentlichten Joseph Puleo und Leonard Horowitz Ende der 1990er Jahre. Puleo hatte sie nach eigener Darstellung aus Bibelversen errechnet. Echt ist der Ursprung der Silben ut, re, mi, fa, sol, la: Sie gehen auf Guido von Arezzo im 11. Jahrhundert zurück. Dass 528 Hertz Erbgut repariert, ist nicht nachgewiesen.

Auch die Wasserkristalle des Japaners Masaru Emoto, die auf schöne Wörter schön wachsen sollen, hielten einer strengen Prüfung nicht stand.

## Warum Klang trotzdem wirkt
Ein langer, leiser Ton lädt dazu ein, langsamer zu atmen und zuzuhören. Klangschalen kommen aus Asien und waren lange wohl einfach Gefäße. Als Instrument der Entspannung wurden sie erst im Westen des 20. Jahrhunderts beliebt.

Probier es: Schlag eine Schale oder ein Glas an und hör zu, bis du sicher bist, dass nichts mehr klingt. Dann bleib noch drei Atemzüge still. Stell keine Schale auf den Körper, wenn du einen Herzschrittmacher hast oder schwanger bist, ohne vorher ärztlich zu fragen. Und hör Töne immer leise.
''',
    category: 'energyWork',
    type: 'practice',
    tags: ['Klang', '432 Hertz', 'Solfeggio', 'Klangschale', 'Chladni'],
    createdAt: DateTime(2024, 2, 24),
  ),
  KnowledgeEntry(
    id: 'ene_038',
    world: 'energie',
    title: 'Holotropes Atmen: Mit dem Atem in andere Räume',
    description:
        'Schnelles, tiefes Atmen kann starke Bilder und Gefühle auslösen. '
        'Woher die Methode kommt und warum man sie nie allein üben sollte.',
    fullContent: '''
In den 1960er Jahren behandelte der Psychiater Stanislav Grof in Prag und später in den USA Patienten mit LSD, damals legal und unter ärztlicher Aufsicht. Als die Substanz verboten wurde, suchte er einen anderen Weg. Mit seiner Frau Christina entwickelte er das holotrope Atmen. Das Wort bedeutet „auf das Ganze zugehend“.

## Wie eine Sitzung aussieht
Zwei Menschen arbeiten zusammen. Einer liegt mit geschlossenen Augen auf einer Matte und atmet schneller und tiefer als sonst, oft zwei bis drei Stunden lang. Dazu läuft laute, treibende Musik. Der andere bleibt wach daneben und passt auf. Danach malt man ein Bild und spricht darüber. Viele berichten von Tränen, Lachen, Bildern aus der Kindheit oder einem Gefühl großer Weite.

## Was im Körper geschieht
Wer zu viel atmet, verliert Kohlendioxid. Die Blutgefäße im Gehirn verengen sich, es kribbelt, die Hände können sich verkrampfen. Dieser Zustand heißt Hyperventilation. Er verändert das Erleben stark, auch ohne jede Substanz. Grof dachte, man begegne dabei auch der eigenen Geburt oder früheren Leben. Das ist seine Deutung.

## Rebirthing
Etwa gleichzeitig entwickelte Leonard Orr in Kalifornien eine Form, bei der man ohne Pause verbunden atmet, manchmal in warmem Wasser. Er glaubte, so das Trauma der Geburt zu heilen. Verwechsle das nicht mit einer anderen „Rebirthing“-Behandlung, bei der Kinder in Decken gepresst wurden. Daran starb im Jahr 2000 in Colorado ein zehnjähriges Mädchen. Solche Zwangsverfahren sind gefährlich und haben mit Atemübungen nichts zu tun.

## Die Grenzen
Ein Gutachten in Schottland warnte 1993 vor Krampfanfällen und Psychosen bei empfindlichen Menschen. Eine bekannte Gemeinschaft setzte ihr Programm daraufhin aus. Nicht geeignet ist es bei Herzkrankheiten, hohem Blutdruck, Glaukom, Epilepsie, schwerem Asthma, in der Schwangerschaft und bei einer Psychose in der eigenen Geschichte.

Übe es nicht allein zu Hause und nie im Wasser. Frag Anbieter nach ihrer Ausbildung, nach einem Vorgespräch und danach, was sie tun, wenn etwas schiefgeht. Eine gute Leitung fragt dich nach deiner Gesundheit, bevor sie dein Geld nimmt.

## Sanfter geht es auch
Atme zehn Minuten lang einfach ohne Pause ein und aus, in deinem normalen Tempo und so weich wie möglich. Auch dabei melden sich oft Gefühle. Du kannst jederzeit aufhören.
''',
    category: 'energyWork',
    type: 'practice',
    tags: ['Atemarbeit', 'Holotrop', 'Grof', 'Rebirthing', 'Bewusstsein'],
    createdAt: DateTime(2024, 2, 25),
  ),
  KnowledgeEntry(
    id: 'ene_039',
    world: 'energie',
    title: 'Leitbahnen und Akupunktur',
    description:
        'Zwölf Bahnen, Hunderte Punkte und feine Nadeln. Was die alte '
        'chinesische Medizin darunter versteht und wobei Akupunktur helfen '
        'kann.',
    fullContent: '''
In der chinesischen Medizin fließt das Qi durch den Körper wie Wasser durch Flüsse. Zwölf Hauptbahnen verbinden das Innere mit der Haut. Im Deutschen nennt man sie Meridiane oder Leitbahnen. An über 300 Punkten soll man das Fließen beeinflussen können, mit Nadeln, Druck oder Wärme.

## Wie alt ist das?
Schon Texte aus Gräbern des 2. Jahrhunderts vor Christus beschreiben Leitbahnen. Das berühmte Lehrbuch des Gelben Kaisers sammelte das Wissen um die Zeitenwende. In China selbst wurde die Akupunktur zeitweise verdrängt. Im 19. Jahrhundert verbannte sie der Kaiserhof aus der medizinischen Akademie. Ab den 1950er Jahren ordnete der Staat die verschiedenen Schulen zu dem, was heute TCM heißt. Im Westen wurde sie nach dem Besuch von Präsident Nixon 1972 bekannt.

## Gibt es die Bahnen?
Wer einen Körper öffnet, findet Adern und Nerven, aber keine Meridiane. Auch mit Messgeräten ließ sich bisher nichts sicher nachweisen. Die alten Ärzte beschrieben wohl, wie Schmerzen ausstrahlen und wo Druck wohltut. Die Karte ist eine Deutung von Erfahrung.

## Wobei Akupunktur helfen kann
Viele große Studien fanden statt, einige davon in Deutschland. Bei Schmerzen in Rücken, Nacken und Knie und zur Vorbeugung von Migräne ging es Menschen mit Akupunktur besser als ohne. Der Abstand zu einer Scheinbehandlung, bei der man an falschen Stellen oder nur oberflächlich sticht, war dagegen klein. Zuwendung, Erwartung und der Reiz der Nadel spielen also vermutlich eine große Rolle. Die gesetzlichen Kassen zahlen sie bei chronischen Schmerzen der Lendenwirbelsäule und bei Kniearthrose.

Bei unerfülltem Kinderwunsch brachte sie in einer großen Auswertung keinen Vorteil.

## Ist sie sicher?
Meistens ja, wenn sterile Einmalnadeln benutzt werden und die Person gut ausgebildet ist. Selten gibt es Infektionen oder eine verletzte Lunge. Sag vorher, wenn du Blutverdünner nimmst, einen Herzschrittmacher hast oder schwanger bist. In Deutschland dürfen nur Ärztinnen, Ärzte und Heilpraktiker Nadeln setzen.

## Ohne Nadel
Ein Griff zum Ausprobieren: Drücke mit Daumen und Zeigefinger sanft die weiche Stelle zwischen Daumen und Zeigefinger der anderen Hand, etwa eine Minute. Viele empfinden das bei Kopfdruck als angenehm. In der Schwangerschaft lässt man diesen Punkt aus Vorsicht weg. Plötzliche, sehr starke Kopfschmerzen gehören sofort in ärztliche Hände.
''',
    category: 'energyWork',
    type: 'article',
    tags: ['Akupunktur', 'Meridiane', 'TCM', 'China', 'Schmerz'],
    createdAt: DateTime(2024, 2, 26),
  ),
  KnowledgeEntry(
    id: 'ene_040',
    world: 'energie',
    title: 'Die Aura: Das Leuchten um den Menschen',
    description:
        'Seit Jahrhunderten malt man Heilige mit Lichtschein. Was Menschen '
        'sehen, die eine Aura wahrnehmen, und was Kirlian-Fotos wirklich '
        'zeigen.',
    fullContent: '''
Ein goldener Schein liegt auf alten Bildern um den Kopf von Buddha, Christus und vielen Heiligen. Das Wort Aura kommt aus dem Griechischen und heißt Hauch. Heute meinen viele damit ein farbiges Feld um jeden Menschen.

## Wie die Farben dazukamen
Um 1900 beschrieb der Theosoph Charles Leadbeater die Aura in genauen Farben und ließ sie malen. Rot stand für Zorn, Blau für Andacht. Der Londoner Arzt Walter Kilner versuchte 1911, sie mit gefärbten Glasplatten für jeden sichtbar zu machen. Andere konnten seine Ergebnisse nicht wiederholen.

## Die Kirlian-Fotos
1939 bemerkte der sowjetische Techniker Semjon Kirlian mit seiner Frau Valentina, dass ein Finger oder ein Blatt auf einer Fotoplatte einen Strahlenkranz zeigt, wenn man hohe Spannung anlegt. Die Bilder sind wunderschön. Was sie zeigen, ist eine elektrische Entladung in der Luft, ein winziges Gewitter. Entscheidend sind Feuchtigkeit, Druck und Spannung. Eine schwitzende Hand leuchtet anders als eine trockene. Auch eine Münze bekommt einen solchen Kranz. Die Aura eines Menschen ist das nicht.

Geräte auf Messen, die ein Foto in bunten Wolken ausgeben, messen meist nur den Hautwiderstand der Hand und rechnen Farben dazu.

## Was sehen Menschen dann?
Manche nehmen tatsächlich etwas wahr. Dafür gibt es gute Erklärungen. Schaust du lange auf jemanden vor einer hellen Wand, entsteht am Rand ein Nachbild. Bei einigen Menschen sind Sinne verbunden, sodass sie zu Gesichtern oder Gefühlen Farben sehen. Das heißt Synästhesie. Und eine Migräne kündigt sich mit Flimmern an, das Ärzte ebenfalls Aura nennen.

In kontrollierten Versuchen, etwa wenn die Person hinter einer Wand stand und nur ihre Aura hervorschauen sollte, gelang das Erkennen nicht besser als durch Raten.

## Eine Übung im Wahrnehmen
Bitte einen Freund, sich vor eine helle Wand zu setzen. Schau zwei Minuten weich an ihm vorbei. Achte auf das Licht am Rand, aber auch auf Haltung, Atem und Gesicht. Frag dich, welche Farbe seine Stimmung heute hätte, und erzähl es ihm. Vielleicht triffst du etwas. Vieles an einem Menschen spüren wir, bevor wir es sagen können.

Stell nie aus einer Aura eine Diagnose. Treten Lichtblitze oder Schleier plötzlich auf, geh gleich in eine Augenarztpraxis.
''',
    category: 'energyWork',
    type: 'article',
    tags: ['Aura', 'Kirlian', 'Leadbeater', 'Wahrnehmung', 'Heiligenschein'],
    createdAt: DateTime(2024, 2, 27),
  ),
  KnowledgeEntry(
    id: 'ene_041',
    world: 'energie',
    title: 'Die Bewusstseinsskala von David Hawkins',
    description:
        'Von Scham bis Erleuchtung, von 20 bis 1.000. Woher die Zahlen stammen '
        'und wie du die Skala nutzen kannst, ohne Menschen einzuteilen.',
    fullContent: '''
David Hawkins lebte von 1927 bis 2012 und war Psychiater in den USA. 1995 erschien sein Buch, das auf Deutsch „Die Ebenen des Bewusstseins“ heißt. Darin ordnet er Gefühle und Haltungen auf einer Skala von 1 bis 1.000. Man findet sie heute auf unzähligen Bildern im Netz.

## Die Stufen in Kürze
- **20 bis 100:** Scham, Schuld, Apathie, Trauer, Angst
- **125 bis 175:** Verlangen, Wut, Stolz
- **200:** Mut. Hier liegt für Hawkins die Grenze, ab der das Leben trägt, statt Kraft zu kosten.
- **250 bis 400:** Neutralität, Bereitwilligkeit, Akzeptanz, Vernunft
- **500 bis 600:** Liebe, Freude, Frieden
- **700 bis 1.000:** Erleuchtung. Dort sieht er Buddha, Krishna und Jesus.

## Woher die Zahlen kommen
Hawkins benutzte den Muskeltest der Kinesiologie. Jemand streckt den Arm aus, der andere drückt darauf und denkt eine Aussage. Bleibt der Arm stark, gelte sie als wahr. So will er sogar Bücher, Länder und Menschen „gemessen“ haben.

Dieser Test wurde mehrfach geprüft, und zwar so, dass keiner der Beteiligten die richtige Antwort kannte. Dann stimmten die Ergebnisse nicht öfter als beim Münzwurf. Wer drückt, verändert unbewusst die Kraft. Die Zahlen sind also keine Messwerte. Sie geben wieder, wie Hawkins die Welt sah. Auch Sätze wie „78 Prozent der Menschheit liegen unter 200“ lassen sich nicht überprüfen.

## Was man damit anfangen kann
Als Landkarte der Gefühle ist die Skala für viele hilfreich. Sie sagt: Wut ist näher am Leben als Erstarrung. Aus Angst wird selten auf einen Schlag Freude, aber vielleicht ein kleiner Mut.

Frag dich in einem schwierigen Moment: Welches Wort aus der Liste passt gerade zu mir? Welches wäre ein einziger Schritt weiter? Was würde ich dort tun?

## Wo sie schadet
Schwierig wird es, wenn man andere damit bewertet. „Du schwingst niedrig“ hilft niemandem, der trauert oder krank ist. Trauer ist keine schlechte Stufe, sondern eine Antwort auf einen Verlust. Und wer an Depressionen leidet, hat keine zu kleine Zahl, sondern eine Krankheit, die man behandeln kann. Triff deshalb auch nie Entscheidungen über Medikamente oder Lebensmittel mit einem Muskeltest.
''',
    category: 'consciousness',
    type: 'article',
    tags: ['Hawkins', 'Bewusstsein', 'Skala', 'Kinesiologie'],
    createdAt: DateTime(2024, 2, 28),
  ),
  KnowledgeEntry(
    id: 'ene_042',
    world: 'energie',
    title: 'Robert Monroe und das Gateway-Programm',
    description:
        'Töne im Kopfhörer, die das Bewusstsein öffnen sollen. Sogar die '
        'US-Armee ließ das prüfen. Was im Bericht von 1983 wirklich steht.',
    fullContent: '''
Robert Monroe verdiente sein Geld mit Radiosendungen. 1958 begann er ungewollt, seinen Körper zu verlassen, so erzählte er es. Weil er sich mit Ton auskannte, suchte er nach Klängen, die solche Zustände leichter machen. Daraus entstanden ein Institut in Virginia und ein Verfahren namens Hemi-Sync.

## Wie es funktioniert
Du hörst über Kopfhörer links einen Ton von zum Beispiel 100 Hertz und rechts einen von 104. Dein Gehirn bildet daraus ein leises Pulsieren, viermal pro Sekunde. Das nennt man binaurale Beats. Monroe wollte damit beide Hirnhälften in denselben Takt bringen. Eine Stimme führt dazu durch Stufen, die er „Focus“ nannte. In Focus 10 schläft der Körper, und der Geist bleibt wach.

## Der Bericht der Armee
1983 schrieb Oberstleutnant Wayne McDonnell für den Geheimdienst des Heeres ein Gutachten über das Gateway-Programm. Es verbindet Hirnforschung, Quantenphysik und Holografie zu einer Erklärung, wie man Raum und Zeit überschreiten könne. Die CIA hat das Papier 2003 freigegeben. Im Netz heißt es oft, sie habe damit die Astralreise bewiesen. Das steht nicht darin. Es ist die Überlegung eines einzelnen Offiziers, ohne eigene Versuche. Er empfahl, vorsichtig weiterzuprobieren.

Lange fehlte in der veröffentlichten Fassung eine Seite. Später tauchte sie beim Institut auf. Wir haben dazu einen eigenen Bereich, in dem du das Papier auf Deutsch lesen kannst.

## Was die Forschung zu den Tönen sagt
2023 prüfte man 14 Studien daraufhin, ob sich die Hirnströme dem Takt anpassen. Fünf fanden das, acht nicht, eine beides. Ob die Töne selbst wirken, bleibt also unklar. Viele Menschen entspannen sich trotzdem gut dabei. Die Ruhe, das Liegen und die Stimme tun sicher das Ihre.

## Wenn du es versuchst
Nimm Kopfhörer, stell sie leise und leg dich ungestört hin. Erwarte nichts Bestimmtes. Höre solche Töne nie beim Autofahren. Bei Epilepsie oder wenn du schon einmal eine Psychose hattest, lass es bitte oder frag vorher ärztlich. Schreib hinterher in zwei Sätzen auf, was war, auch wenn es nur ein Nickerchen gewesen ist.
''',
    category: 'consciousness',
    type: 'practice',
    tags: ['Monroe', 'Gateway', 'Hemi-Sync', 'CIA', 'binaurale Beats'],
    createdAt: DateTime(2024, 3, 1),
  ),
  KnowledgeEntry(
    id: 'ene_043',
    world: 'energie',
    title: 'Fernwahrnehmung: Die Seher der Geheimdienste',
    description:
        'Über 20 Jahre bezahlten US-Behörden Menschen dafür, Orte mit dem '
        'Geist zu sehen. Was in den freigegebenen Akten steht und wie es '
        'ausging.',
    fullContent: '''
Ein Mann sitzt in einem kahlen Raum. Er bekommt nur eine Zahl und soll zeichnen, was er sieht. Das Ziel liegt Tausende Kilometer entfernt. Was wie ein Film klingt, war ein Programm der USA.

## Wie es begann
1972 untersuchten die Physiker Russell Targ und Harold Puthoff am Stanford Research Institute Menschen mit angeblich besonderen Gaben. Die CIA zahlte dafür, weil sie glaubte, die Sowjetunion forsche ebenfalls daran. 1974 erschien ein Aufsatz in der Zeitschrift Nature. Später übernahmen Armee und Militärgeheimdienst. Das Programm bekam viele Namen. Der letzte war Stargate. Insgesamt kostete es rund 20 Millionen Dollar.

Zu den bekanntesten Teilnehmern gehörten der Künstler Ingo Swann, der frühere Polizist Pat Price und der Soldat Joseph McMoneagle. McMoneagle soll 1979 ein riesiges U-Boot in einer Halle beschrieben haben, bevor es auf Satellitenbildern zu sehen war. Anhänger nennen das einen großen Erfolg. Andere weisen darauf hin, wie viele Beschreibungen daneben lagen.

## Das Ende
1995 ließ die CIA alles prüfen. Die Statistikerin Jessica Utts schrieb, die Laborversuche zeigten einen kleinen Effekt, der sich nicht mit Zufall erklären lasse. Der Psychologe Ray Hyman hielt dagegen: Die Versuche seien nicht sauber genug und von anderen nicht wiederholt. Einig war sich das Gutachten in einem Punkt. In all den Jahren habe Fernwahrnehmung nie Hinweise geliefert, mit denen ein Geheimdienst etwas anfangen konnte. Das Programm wurde beendet.

Zuvor hatten Forscher in den frühen Protokollen versteckte Hinweise gefunden, etwa Angaben zur Reihenfolge der Ziele. Damit ließen sich manche Treffer ohne besondere Gabe erklären.

## Lies selbst
Tausende Seiten sind im Lesesaal der CIA frei zugänglich, mit Zeichnungen, Protokollen und Streit zwischen den Beteiligten. Es ist eines der merkwürdigsten Archive der Welt.

## Und du?
In unserem Übungsbereich kannst du es mit verdeckten Bildern versuchen. Schreib zuerst auf, was kommt: Formen, Farben, Gefühle. Deute nicht zu früh. Zähle ehrlich auch die Nieten. Erst über viele Versuche siehst du, ob es mehr ist als Glück. Und nutze solche Eindrücke nie, um nach Vermissten zu suchen oder jemanden zu beschuldigen.
''',
    category: 'consciousness',
    type: 'practice',
    tags: [
      'Fernwahrnehmung',
      'Remote Viewing',
      'Stargate',
      'CIA',
      'Geheimdienst',
    ],
    createdAt: DateTime(2024, 3, 2),
  ),
  KnowledgeEntry(
    id: 'ene_044',
    world: 'energie',
    title: 'Nahtoderfahrungen',
    description:
        'Menschen, deren Herz stillstand, erzählen von Licht, Frieden und '
        'Begegnungen. Was Kardiologen darüber herausgefunden haben.',
    fullContent: '''
1975 schrieb der Arzt Raymond Moody das Buch „Leben nach dem Tod“. Er hatte Menschen befragt, die fast gestorben wären. Ihre Berichte ähnelten sich: Frieden, ein Blick auf den eigenen Körper, ein Tunnel, ein Licht, verstorbene Angehörige, ein Rückblick auf das Leben und eine Grenze, an der sie umkehrten.

## Was Ärzte fanden
Der Kardiologe Pim van Lommel befragte in zehn niederländischen Krankenhäusern 344 Menschen, die nach einem Herzstillstand wiederbelebt worden waren. 62 von ihnen, also 18 Prozent, erinnerten sich an etwas. Die Dauer des Stillstands oder die Medikamente erklärten nicht, warum gerade sie. Jahre später hatten sie weniger Angst vor dem Tod und waren oft mitfühlender geworden.

Die AWARE-Studie begleitete bis 2014 über 2.000 Herzstillstände. 140 Überlebende wurden befragt, 101 beantworteten alle Fragen. Neun Prozent von ihnen berichteten von einer Nahtoderfahrung. Ein Mann beschrieb Vorgänge im Raum, die sich bestätigen ließen. In den Zimmern waren Bilder auf hohen Regalen versteckt, die nur von oben zu sehen waren. Keiner hat eines gesehen. Das Ereignis des Mannes fand allerdings in einem Raum ohne solches Regal statt.

## Wie man es erklären kann
Manche Forscher denken an Sauerstoffmangel, an Botenstoffe oder an eine Stelle im Gehirn, die unser Körpergefühl zusammensetzt. Bei sterbenden Menschen hat man kurz vor oder nach dem Stillstand noch einmal geordnete Hirnströme gemessen. Van Lommel und andere fragen dagegen, ob Bewusstsein wirklich nur im Gehirn entsteht. Entschieden ist das nicht. Niemand, der befragt wurde, war unumkehrbar tot.

Nicht jede Erfahrung ist schön. Einige Menschen erleben Leere oder Angst und sprechen aus Scham nicht darüber.

## Wenn du so etwas erlebt hast
Du bist nicht allein, und du bist nicht verrückt. Schreib auf, woran du dich erinnerst. Erzähl es jemandem, der zuhört, ohne gleich zu deuten. In Deutschland gibt es das Netzwerk Nahtoderfahrung.

## Wenn dich das Thema aus einem anderen Grund anzieht
Vielleicht vermisst du jemanden. Dann kann es trösten, dass viele, die nahe dran waren, von Frieden sprechen. Und falls du selbst daran denkst, nicht mehr leben zu wollen: Bitte sprich heute mit jemandem. Die Telefonseelsorge ist unter 0800 1110111 Tag und Nacht da, kostenlos und anonym. Bei akuter Gefahr ruf die 112.
''',
    category: 'consciousness',
    type: 'article',
    tags: ['Nahtod', 'Moody', 'van Lommel', 'Tod', 'Bewusstsein'],
    createdAt: DateTime(2024, 3, 3),
  ),
  KnowledgeEntry(
    id: 'ene_045',
    world: 'energie',
    title: 'Die Akasha-Chronik',
    description:
        'Ein kosmisches Gedächtnis, in dem alles aufgezeichnet ist. Woher die '
        'Vorstellung kommt und was Edgar Cayce darin gelesen haben wollte.',
    fullContent: '''
Stell dir eine Bibliothek vor, in der jeder Gedanke, jede Tat und jedes Gefühl aufbewahrt ist, von allen Wesen und zu allen Zeiten. So beschreiben Menschen die Akasha-Chronik.

## Indisches Wort, europäische Idee
Akasha ist Sanskrit und bedeutet Himmel oder Raum. In der indischen Philosophie ist es das feinste der fünf Elemente, das den Klang trägt. Von einer Chronik steht in diesen alten Texten nichts. Diese Idee entstand Ende des 19. Jahrhunderts in der Theosophischen Gesellschaft um Helena Blavatsky. Alfred Percy Sinnett schrieb 1883 von einem bleibenden Abdruck im Akasha. Charles Leadbeater benutzte 1899 den Namen Akasha-Aufzeichnungen und meinte, Hellsichtige könnten darin lesen.

Rudolf Steiner schrieb ab 1904 Aufsätze „Aus der Akasha-Chronik“. Darin schildert er Atlantis und frühere Zustände der Erde. Später löste er sich von der Theosophie und gründete die Anthroposophie. Manches darin, etwa seine Aussagen über „Menschenrassen“, ist aus heutiger Sicht abwertend und wird zu Recht kritisiert.

## Der schlafende Prophet
Der Amerikaner Edgar Cayce legte sich hin, schloss die Augen und beantwortete in einer Art Trance Fragen. Rund 14.000 dieser Sitzungen wurden mitgeschrieben. Oft ging es um Krankheiten, oft um frühere Leben in Atlantis. Er sagte, er lese im „Buch des Lebens“. Manche seiner Vorhersagen trafen nicht ein, zum Beispiel sollte 1958 in den USA eine Waffe aus Atlantis wiederentdeckt werden.

## Gibt es sie?
Beweisen lässt sich die Chronik nicht. Wer in ihr liest, sieht meist, was zu seiner Zeit und zu seinem Glauben passt. Verwandte Gedanken findet man in vielen Religionen: das Buch des Lebens in der Bibel oder die Schreiberengel im Islam. Offenbar wünschen sich Menschen, dass nichts verloren geht. C. G. Jung sprach vom kollektiven Unbewussten. Er meinte damit aber gemeinsame seelische Bilder, keine Aufzeichnung.

## Eine Reise nach innen
Setz dich still hin und stell dir ein Haus voller Bücher vor. Eines trägt deinen Namen. Schlag es irgendwo auf. Was steht da? Nimm es als Botschaft aus deinem Inneren und nicht als Befehl. Geführte Sitzungen gegen Geld kannst du ausprobieren, wenn es dir Freude macht. Glaub aber niemandem, der daraus Krankheiten, Todestage oder einen Fluch liest, gegen den nur er helfen kann.
''',
    category: 'consciousness',
    type: 'article',
    tags: ['Akasha', 'Theosophie', 'Steiner', 'Cayce', 'Gedächtnis'],
    createdAt: DateTime(2024, 3, 4),
  ),
  KnowledgeEntry(
    id: 'ene_046',
    world: 'energie',
    title: 'Schattenarbeit nach C. G. Jung',
    description:
        'Was du an anderen nicht ausstehen kannst, erzählt oft etwas über '
        'dich. Wie du dem eigenen Schatten freundlich begegnest.',
    fullContent: '''
Als Kind lernst du schnell, was gut ankommt. Sei nicht so laut. Jungen weinen nicht. Sei nicht neidisch. Also steckst du das Unerwünschte weg. Es verschwindet aber nicht. Der Schweizer Psychiater Carl Gustav Jung nannte diesen verborgenen Teil den Schatten.

## Was darin liegt
Nicht nur Schlechtes. Neben Wut, Neid und Gier steckt dort oft auch Lebendiges: Mut, Spieltrieb, Lust, der Wunsch, gesehen zu werden. Wer gelernt hat, immer bescheiden zu sein, versteckt vielleicht sein Talent.

Jung glaubte, dass auch Völker einen Schatten haben. Wenn eine Gruppe alles Böse bei einer anderen sieht, wird es gefährlich. Er selbst hat sich in den 1930er Jahren über die Psyche von Juden und „Ariern“ in einer Weise geäußert, die man ihm bis heute zu Recht vorwirft. Auch das gehört zu seiner Geschichte.

## Woran du ihn erkennst
- **Heftiger Ärger:** Jemand ist „so egoistisch“, und du kommst nicht darüber hinweg. Andere zucken nur mit den Schultern.
- **Bewunderung:** Auch das, was du an anderen anhimmelst, kann ein Stück von dir sein.
- **Versprecher, Träume, Witze:** Da rutscht etwas heraus.
- **Der Satz „Ich bin nie …“:** Dort lohnt es sich zu schauen.

Nicht jeder Ärger ist eine Projektion. Wenn dich jemand schlecht behandelt, ist deine Wut richtig.

## Eine Übung in vier Schritten
- Schreib über einen Menschen, der dich aufregt, drei wütende Sätze.
- Frag dich bei jedem: Wo kenne ich das von mir, und sei es nur als Wunsch?
- Überlege, wovor dich dieser Teil einmal schützen wollte.
- Gib ihm einen kleinen, guten Platz. Aus „egoistisch“ könnte werden: Am Samstag gehört eine Stunde nur mir.

## Nicht übertreiben
Es geht nicht darum, alles auszuleben, und auch nicht darum, sich ständig zu zerlegen. Ein freundlicher Blick reicht. Manches im Schatten ist keine verdrängte Eigenschaft, sondern eine Verletzung. Wenn beim Schreiben Bilder kommen, die dich überrollen, hör auf, steh auf, benenne fünf Dinge im Raum. Such dir für diese Arbeit eine Therapeutin oder einen Therapeuten. Unter 116 117 bekommst du Termine für ein erstes Gespräch.

Wer seinen Schatten kennt, wird nicht vollkommen. Aber er wird milder, mit sich und mit den anderen.
''',
    category: 'consciousness',
    type: 'practice',
    tags: ['Schatten', 'Jung', 'Projektion', 'Selbsterkenntnis'],
    createdAt: DateTime(2024, 3, 5),
  ),
  KnowledgeEntry(
    id: 'ene_047',
    world: 'energie',
    title: 'Heilige Geometrie',
    description:
        'Blume des Lebens, Goldener Schnitt und platonische Körper. Was daran '
        'uralt ist, was neu und wo die Natur wirklich so zeichnet.',
    fullContent: '''
Ein Zirkel, ein Lineal und viel Geduld: Mit diesen Mitteln haben Menschen Tempel, Moscheen und Kathedralen entworfen. Viele sahen darin mehr als Technik. Wer Formen versteht, dachten sie, versteht den Schöpfer.

## Die Blume des Lebens
Sie besteht aus Kreisen, die sich überlappen. Im Osiris-Tempel im ägyptischen Abydos ist sie in roter Farbe auf Granitsäulen gezeichnet. Oft wird behauptet, sie sei dort 10.000 Jahre alt und in den Stein gebrannt. Fachleute halten sie für Kritzeleien von Besuchern aus viel späterer Zeit, wohl aus den Jahrhunderten um Christi Geburt oder danach. Das Muster selbst gibt es in vielen Kulturen, weil es beim Spielen mit dem Zirkel von allein entsteht. Den Namen machte Drunvalo Melchizedek in den 1990er Jahren bekannt.

## Der Goldene Schnitt
Teilt man eine Strecke so, dass sich das Ganze zum größeren Teil verhält wie dieser zum kleineren, erhält man etwa 1,618. Schon Euklid beschrieb das. In der Anordnung von Sonnenblumenkernen und Tannenzapfen steckt diese Zahl wirklich, denn so passen die Samen am dichtesten zusammen. Beim Parthenon, bei der Mona Lisa und bei der Schale des Nautilus wird sie dagegen gern hineingelesen. Die Nautilusschale ist zwar eine schöne Spirale, aber meist eine andere.

## Die fünf Körper Platons
Es gibt genau fünf Körper, deren Flächen alle gleich und regelmäßig sind: Tetraeder, Würfel, Oktaeder, Dodekaeder und Ikosaeder. Platon ordnete sie Feuer, Erde, Luft, dem All und dem Wasser zu. 1596 schachtelte Johannes Kepler sie ineinander, um die Abstände der Planeten zu erklären. Es war wunderschön und stimmte nicht. Kepler mochte die Idee sein Leben lang, rechnete aber weiter und fand die wahren Bahnen: Ellipsen. Vielleicht ist das die schönste Geschichte dieses Themas.

## Zeichne selbst
Nimm einen Zirkel. Zeichne einen Kreis. Setz die Spitze auf den Rand und zeichne mit gleicher Öffnung den nächsten. Dann auf jeden Schnittpunkt wieder. Nach sieben Kreisen hast du eine Blüte, nach 19 die Blume des Lebens.

Es braucht keine Karten, Aufkleber oder Wasserflaschen mit diesem Zeichen, die Strahlung abwehren sollen. Dafür gibt es keinen Nachweis. Die Wirkung entsteht beim Zeichnen: Die Hand wird ruhig, und der Kopf wird still.
''',
    category: 'consciousness',
    type: 'article',
    tags: [
      'Geometrie',
      'Blume des Lebens',
      'Goldener Schnitt',
      'Platon',
      'Kepler',
    ],
    createdAt: DateTime(2024, 3, 6),
  ),
  KnowledgeEntry(
    id: 'ene_048',
    world: 'energie',
    title: 'Schamanismus',
    description:
        'Trommel, Trance und Geister. Wer die Schamanen Sibiriens waren, was '
        'im Westen daraus wurde und wie du dich respektvoll näherst.',
    fullContent: '''
Das Wort Schamane stammt aus der Sprache der Ewenken in Sibirien. Reisende brachten es im 17. Jahrhundert nach Europa. Bei diesen Völkern war der Schamane jemand, der in Trance zu den Geistern ging, um Kranken zu helfen, Seelen zurückzuholen oder Wild zu finden. Oft wollte er das gar nicht. Man erzählte, die Geister hätten ihn mit einer schweren Krankheit gerufen.

## Ein Wort für vieles
Heute nennt man auch Heilerinnen in Korea, im Amazonasgebiet oder in der Mongolei so. Sie selbst haben eigene Namen und eigene Wege. Viele Forscher warnen davor, alles in einen Topf zu werfen. Dass Höhlenbilder der Steinzeit von Schamanen stammen, ist möglich, aber nicht bewiesen.

In der Sowjetunion wurden Schamanen verfolgt, ihre Trommeln beschlagnahmt, viele eingesperrt oder getötet. Seit den 1990er Jahren lebt die Tradition an manchen Orten wieder auf.

## Der westliche Weg
Der Völkerkundler Michael Harner lebte bei Völkern am Amazonas. 1980 schrieb er „Der Weg des Schamanen“. Er suchte nach dem, was viele Kulturen gemeinsam haben, und lehrte eine Reise zur Trommel, ohne Pflanzen und ohne festen Glauben. Die meisten Kurse in Europa gehen darauf zurück. Kritiker sagen, so werde aus lebendigen Traditionen ein Baukasten. Besonders Angehörige der Lakota haben sich gegen Menschen gewehrt, die ihre Zeremonien verkaufen.

## Die Trommelreise
Man liegt mit geschlossenen Augen, hört etwa vier Schläge pro Sekunde und stellt sich einen Eingang in die Erde vor, eine Höhle oder einen Baum. Dort begegnet man vielleicht einem Tier und stellt ihm eine Frage. Nach 15 bis 20 Minuten ruft ein anderer Rhythmus zurück. Ob du Geister triffst oder dein eigenes Inneres, darfst du offenlassen. In der App gibt es dafür einen eigenen Bereich.

## Mit Respekt und Vorsicht
- Frag, von wem jemand gelernt hat und ob er dafür die Erlaubnis hat.
- Nenn dich nach einem Wochenende nicht Schamane.
- Schwitzhütten können gefährlich werden. 2009 starben in Arizona drei Menschen nach einer überhitzten Zeremonie eines Seminarleiters.
- Bei einer Psychose oder schweren Depression sind solche Reisen nicht das Richtige. Sie ersetzen auch keine Behandlung.

Vielleicht beginnt es viel einfacher: Geh hinaus und grüße einen Baum, an dem du jeden Tag vorbeikommst.
''',
    category: 'consciousness',
    type: 'practice',
    tags: ['Schamanismus', 'Trommel', 'Sibirien', 'Harner', 'Krafttier'],
    createdAt: DateTime(2024, 3, 7),
  ),
  KnowledgeEntry(
    id: 'ene_049',
    world: 'energie',
    title: 'Ayahuasca, Kambo und San Pedro',
    description:
        'Heilige Pflanzen für die einen, verbotene Stoffe für die anderen. '
        'Herkunft, Rechtslage und Gefahren, die Anbieter oft verschweigen.',
    fullContent: '''
Im Amazonasgebiet heilen und beten Menschen seit Generationen mit Pflanzen, die das Bewusstsein verändern. Inzwischen reisen viele dafür nach Peru, und auch in Europa gibt es heimliche Treffen. Dieser Text erklärt, worum es geht. Er ist keine Anleitung und keine Empfehlung.

## Was es ist
- **Ayahuasca** ist ein Sud aus einer Liane und den Blättern eines Strauchs. Der Strauch enthält DMT. Die Liane hemmt ein Enzym, das den Stoff sonst im Darm abbauen würde. Die Wirkung dauert Stunden. Fast alle erbrechen.
- **San Pedro** ist ein Kaktus aus den Anden mit Meskalin. Abbildungen gibt es schon im alten Peru vor über 2.000 Jahren.
- **Kambo** ist keine Pflanze, sondern das Hautsekret eines Frosches. Es wird in kleine Brandwunden gestrichen und löst heftiges Erbrechen und Herzrasen aus. Der Frosch wird dafür gefesselt und gereizt.

## Die Rechtslage in Deutschland
DMT und Meskalin stehen in der Anlage I des Betäubungsmittelgesetzes. Das sind Stoffe, die weder verschrieben noch gehandelt werden dürfen. Auch Pflanzen und Zubereitungen fallen darunter, wenn sie als Rauschmittel dienen sollen. Besitz, Einfuhr, Weitergabe und Verabreichen können mit Geldstrafe oder Gefängnis bestraft werden. Eine Ausnahme für Zeremonien gibt es nicht. Kambo ist nicht ausdrücklich genannt. Wer es verabreicht, kann sich aber wegen Körperverletzung oder unerlaubter Heilkunde strafbar machen. In Australien ist es seit 2021 verboten.

## Die Gefahren
- **Medikamente:** Ayahuasca zusammen mit Mitteln gegen Depressionen kann ein Serotonin-Syndrom auslösen. Das ist lebensgefährlich. Dasselbe gilt für manche Schmerzmittel, Hustenmittel und andere Drogen. Setz deshalb auch nie eigenmächtig Medikamente ab.
- **Herz und Kreislauf:** Blutdruck und Puls steigen.
- **Psyche:** Bei einer Veranlagung kann eine Psychose ausbrechen.
- **Kambo:** Es gibt Berichte über Todesfälle, schwere Störungen des Salzhaushalts und Leberschäden.
- **Übergriffe:** Frauen haben von sexueller Gewalt durch Leiter von Zeremonien berichtet. Wer berauscht ist, kann sich kaum wehren.

Bei Krämpfen, Ohnmacht, hohem Fieber, Verwirrtheit oder Brustschmerzen ruf sofort die 112 und sag offen, was genommen wurde. Der Giftnotruf hilft ebenfalls rund um die Uhr. Für Helfer zählt dein Leben und nicht die Anzeige.

## Und die Forschung?
In Brasilien wurde Ayahuasca in kleinen Studien bei schweren Depressionen untersucht. Die ersten Ergebnisse machen Hoffnung. Sie entstanden in der Klinik, mit geprüften Teilnehmern und Ärzten am Bett. Auf ein Treffen im Wohnzimmer lassen sie sich nicht übertragen.

## Ein anderer Weg
Wenn du dich nach einer tiefen Erfahrung sehnst, gibt es Stille, Trommel, Fasten unter Anleitung, Traumarbeit und lange Wege zu Fuß. Wenn du Heilung suchst, weil es dir schlecht geht, dann fang bitte bei einem Menschen an, der dich auch nächste Woche noch begleitet. Anonyme Hilfe rund um Drogen bekommst du bei jeder Suchtberatung, kostenlos.
''',
    category: 'consciousness',
    type: 'article',
    tags: ['Ayahuasca', 'Kambo', 'San Pedro', 'DMT', 'Recht', 'Gefahr'],
    createdAt: DateTime(2024, 3, 8),
  ),
  KnowledgeEntry(
    id: 'ene_050',
    world: 'energie',
    title: 'Aufwachen: Der Weg und seine schwierigen Zeiten',
    description:
        'Was viele spirituelles Erwachen nennen, wie du Übung in den Alltag '
        'bringst und woran du merkst, dass du Hilfe brauchst.',
    fullContent: '''
Manche beschreiben es als Blitz, andere als langsames Hellwerden. Plötzlich fühlt sich die Welt verbunden an, oder das alte Leben passt nicht mehr. In vielen Religionen gibt es Wörter dafür: Satori im Zen, Samadhi im Yoga, die dunkle Nacht der Seele bei Johannes vom Kreuz.

## Das dritte Auge und die Zirbeldrüse
Mitten im Gehirn sitzt ein erbsengroßes Organ in der Form eines Pinienzapfens. Der Philosoph Descartes hielt es für den Sitz der Seele. Heute weiß man, dass es das Hormon Melatonin bildet, das den Schlaf steuert. Im Netz liest man, es sei durch Fluorid verkalkt und könne gereinigt werden. Verkalkungen kommen tatsächlich häufig vor, schon bei jungen Menschen und auch ohne Fluorid. Dass sie das Bewusstsein verschließen oder eine Kur sie auflöst, ist nicht gezeigt. Auch dass die Drüse beim Menschen das Rauschmittel DMT ausschüttet, ist eine Vermutung. Wenn du ihr etwas Gutes tun willst, mach abends das Licht aus.

## Wenn es schwer wird
Forscher befragten 2017 Meditierende und ihre Lehrer nach belastenden Erfahrungen. Sie hörten von Angst, Schlaflosigkeit, fremden Gefühlen im eigenen Körper und dem Verlust von Sinn. Manches ging nach Tagen vorbei, anderes dauerte Monate. Geholfen haben oft weniger Übung, Bewegung, gutes Essen und Menschen, die zuhören.

Hol dir ärztliche Hilfe, wenn du mehrere Nächte kaum schläfst, Stimmen hörst, dich verfolgt oder auserwählt fühlst oder den Alltag nicht schaffst. Das ist keine Schwäche im Glauben. Bei Gedanken, dir etwas anzutun, ruf die 112 oder die Telefonseelsorge unter 0800 1110111.

## Die Abkürzung, die keine ist
1984 prägte der Psychologe John Welwood den Ausdruck spirituelles Ausweichen. Er meinte Menschen, die mit schönen Sätzen an ihren Gefühlen vorbeigehen: „Alles hat seinen Sinn“, „Wut ist niedrige Energie“. Aber Trauer will betrauert und Streit geklärt werden. Wer wirklich wacher wird, merkt es meist daran, dass er mit anderen freundlicher umgeht und seine Rechnungen bezahlt.

## Dein Weg in den Alltag
- Wähle eine einzige Übung und bleib 30 Tage dabei, lieber fünf Minuten täglich als eine Stunde im Monat.
- Verbinde sie mit etwas Festem, zum Beispiel dem ersten Kaffee.
- Schreib einmal in der Woche drei Zeilen: Was war, was war schwer, wofür bin ich dankbar?
- Such dir jemanden, mit dem du darüber sprechen kannst.
- Prüfe Lehrer: Darfst du Fragen stellen, Nein sagen und gehen?

Im Netz stehen unter vielen Sprüchen die Namen Buddha oder Rumi, obwohl sie sie nie gesagt haben. Das macht die Sätze nicht immer falsch. Aber es zeigt, worauf es ankommt: Glaub nicht, weil ein großer Name darunter steht. Probier aus, was dich ruhiger, ehrlicher und liebevoller macht.
''',
    category: 'consciousness',
    type: 'practice',
    tags: ['Erwachen', 'Integration', 'Zirbeldrüse', 'Krise', 'Alltag'],
    createdAt: DateTime(2024, 3, 9),
  ),
];
