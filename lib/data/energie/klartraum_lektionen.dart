// Thirty lessons of the lucid dreaming course, one for each day. Facts come
// from the sources in klartraum_techniken.dart.

class KlartraumTag {
  const KlartraumTag(this.titel, this.text, this.tagsueber, this.abends);

  final String titel;
  final String text;

  /// Exercise for the day and for the evening.
  final String tagsueber;
  final String abends;
}

/// Themes of the weeks, each with its first day.
const klartraumWochen = {
  1: 'Woche 1: Träume behalten',
  8: 'Woche 2: Wach werden am Tag',
  15: 'Woche 3: Die Nacht vorbereiten',
  22: 'Woche 4: Im Traum handeln',
  29: 'Abschluss',
};

const klartraumTage = [
  KlartraumTag(
    'Was ein Klartraum ist',
    'In einem Klartraum weißt du, dass du träumst, während der Traum noch '
        'läuft. Du musst dafür nichts steuern. Das Wissen allein genügt.\n\n'
        'Der Name „lucid dream“ stammt vom niederländischen Arzt und Dichter '
        'Frederik van Eeden, der 1913 einen Aufsatz darüber schrieb. Etwa die '
        'Hälfte aller Erwachsenen hat so etwas schon einmal erlebt, knapp ein '
        'Viertel sogar jeden Monat.\n\n'
        'Du lernst hier also nichts Fremdes. Du übst etwas, das dein Kopf '
        'wahrscheinlich schon kann.',
    'Überleg, ob du schon einmal im Traum gemerkt hast, dass du träumst. Was '
        'hat dich darauf gebracht?',
    'Leg Heft und Stift neben das Bett oder lass das Handy im Dunkelmodus '
        'bereit. Sag dir beim Einschlafen: Morgen früh erinnere ich mich.',
  ),
  KlartraumTag(
    'Still liegen bleiben',
    'Träume verschwinden schnell. Wer sofort aufspringt oder aufs Handy schaut, '
        'verliert sie oft in wenigen Augenblicken.\n\n'
        'Bleib nach dem Aufwachen liegen, so wie du gerade liegst. Halt die '
        'Augen geschlossen. Frag dich: Wo war ich eben? Oft kommt erst ein '
        'Gefühl, dann ein Bild, dann die ganze Szene.\n\n'
        'In einer Studie mit 355 Menschen gehörte gutes Erinnern zu den '
        'Dingen, die mit Klarträumen zusammenhingen. Deshalb beginnen wir '
        'damit.',
    'Übe es einmal am Tag: Schließ die Augen und hol dir die letzten zehn '
        'Minuten Bild für Bild zurück.',
    'Stell den Wecker so, dass du morgens fünf ruhige Minuten hast.',
  ),
  KlartraumTag(
    'Der erste Satz zählt',
    'Schreib den Traum in der Gegenwart auf: Ich gehe durch ein Haus. So '
        'bleibst du näher dran als mit „ich ging“.\n\n'
        'Er muss nicht schön klingen. Schreib auch Bruchstücke: Blau, Treppe, '
        'jemand lacht. Beim Schreiben kommt häufig mehr zurück.\n\n'
        'Gib jedem Traum eine Überschrift, wie einem Film. Daran erkennst du ihn '
        'nach Wochen wieder.',
    'Schau in dein Morgenprotokoll. Gibt es einen Traum ohne Überschrift? '
        'Dann gib ihm eine.',
    'Lies vor dem Einschlafen deinen letzten Traum noch einmal.',
  ),
  KlartraumTag(
    'Auch leere Nächte zählen',
    'An manchen Morgen ist nichts da. Das ist normal und kein Rückschritt. Trag '
        'es trotzdem ein, denn nur so siehst du später deinen echten '
        'Fortschritt.\n\n'
        'Oft hilft es, die Schlafhaltung zu wechseln. Dreh dich langsam in die '
        'Lage, in der du sonst liegst, und frag noch einmal: Wo war ich eben?\n\n'
        'Schreib dann wenigstens die Stimmung auf, mit der du wach geworden '
        'bist. Sie ist der Faden, an dem der Traum hing.',
    'Achte heute dreimal darauf, welche Stimmung gerade da ist. Ein Wort '
        'genügt.',
    'Geh eine Viertelstunde früher schlafen als gestern.',
  ),
  KlartraumTag(
    'Wer kommt vor?',
    'Schau dir deine Träume der letzten Tage an. Welche Menschen, Orte und '
        'Dinge kommen immer wieder? Schule, Wasser, ein altes Auto, jemand, '
        'der längst weggezogen ist?\n\n'
        'Solche Wiederholungen nennen Klarträumer Traumzeichen. Sie sind deine '
        'persönlichen Wegweiser. Wenn du sie kennst, kannst du sie im Traum '
        'wiedererkennen.\n\n'
        'Im Traumtagebuch der App zählt die Musteransicht diese Zeichen für '
        'dich zusammen.',
    'Schreib drei Dinge auf, die in deinen Träumen öfter vorkommen.',
    'Nimm eines davon und stell dir vor, wie es heute Nacht auftaucht und du '
        'denkst: Das kenne ich. Ich träume.',
  ),
  KlartraumTag(
    'Das Unmögliche bemerken',
    'Im Traum ist oft etwas falsch, und niemand wundert sich. Die Großmutter '
        'lebt noch. Der Flur ist doppelt so lang. Es ist Tag, obwohl es eben '
        'Nacht war.\n\n'
        'Der Verstand findet sofort eine Ausrede. Genau dieses „Ach so“ darfst '
        'du dir abgewöhnen.\n\n'
        'Teile deine Traumzeichen in vier Gruppen: falscher Ort, falsche Zeit, '
        'falsche Menschen, falsche Naturgesetze. Welche Gruppe ist bei dir am '
        'stärksten?',
    'Sag heute jedes Mal „Das ist seltsam“, wenn dich etwas überrascht. Auch '
        'bei Kleinigkeiten.',
    'Lies einen alten Traum und such die Stelle, an der du es hättest merken '
        'können.',
  ),
  KlartraumTag(
    'Dein Wochenblick',
    'Eine Woche liegt hinter dir. Öffne die Statistik: Wie oft hast du dich '
        'erinnert? Diese Zahl ist dein Ausgangspunkt, kein Zeugnis.\n\n'
        'Wer sich an drei von sieben Nächten erinnert, hat schon gutes Material. '
        'Sind es weniger, dann bleib ruhig noch ein paar Tage bei den Übungen '
        'dieser Woche. Der Kurs wartet auf dich.\n\n'
        'Die Forscher in Australien haben es genauso gemacht: erst eine Woche '
        'nur beobachten, dann üben.',
    'Schreib einen Satz auf: Warum möchte ich klar träumen?',
    'Lies diesen Satz vor dem Einschlafen leise vor.',
  ),
  KlartraumTag(
    'Wach oder Traum?',
    'Ab heute prüfst du mehrmals am Tag, ob du wach bist. Das heißt '
        'Realitätscheck. Was du am Tag oft tust, taucht irgendwann auch im '
        'Traum auf.\n\n'
        'So geht es: Schließ die Lippen und versuch, durch den Mund '
        'einzuatmen. Wach geht das nicht. Im Traum strömt die Luft oft '
        'trotzdem.\n\n'
        'Mach es nie so, dass es gefährlich wäre, wenn du wach bist. Kein '
        'Springen, kein Schritt auf die Straße. Atmen reicht.',
    'Mach den Atemcheck fünfmal. Frag dich dabei ehrlich: Träume ich gerade?',
    'Stell dir deine Erinnerungen ein. Wähl Zeiten, zu denen du kurz innehalten '
        'kannst.',
  ),
  KlartraumTag(
    'Schau auf deine Hände',
    'Ein zweiter Check, der auch in Studien benutzt wurde: Drück die Finger '
        'einer Hand gegen die Handfläche der anderen. Im Traum gehen sie '
        'manchmal hindurch.\n\n'
        'Schau dir dabei die Hände genau an. Wie viele Finger sind es? Bleibt '
        'das Bild gleich, wenn du kurz wegsiehst?\n\n'
        'Wichtig ist nicht die Geste, sondern die Frage dahinter. Wer nur '
        'mechanisch drückt, drückt auch im Traum mechanisch weiter.',
    'Fünf Checks mit den Händen. Nimm dir für jeden zehn Sekunden Zeit.',
    'Schau vor dem Einschlafen einige Minuten auf deine Handflächen und denk: '
        'Wenn ich heute Nacht meine Hände sehe, weiß ich, dass ich träume.',
  ),
  KlartraumTag(
    'Woher komme ich gerade?',
    'Im Traum bist du plötzlich irgendwo. Selten weißt du, wie du dorthin '
        'gekommen bist. Das ist ein starkes Zeichen.\n\n'
        'Frag dich beim Check deshalb zusätzlich: Was habe ich vor zehn Minuten '
        'getan? Und davor? Wach findest du den Faden. Im Traum reißt er ab.\n\n'
        'Diese Frage braucht keine Geste und fällt niemandem auf. Du kannst sie '
        'im Bus stellen, im Büro oder beim Kochen.',
    'Fünfmal die Frage: Wie bin ich hierhergekommen?',
    'Geh den Tag im Bett rückwärts durch, vom Zähneputzen bis zum Aufstehen.',
  ),
  KlartraumTag(
    'Der richtige Moment',
    'Ein Check nach der Uhr ist gut. Noch besser ist ein Check, wenn etwas zu '
        'deinen Traumzeichen passt.\n\n'
        'Träumst du oft von Treppen? Dann prüfe bei jeder Treppe. Von '
        'Wasser? Dann beim Händewaschen. So verbindest du das Zeichen mit der '
        'Frage.\n\n'
        'Auch starke Gefühle sind ein guter Anlass. Im Traum erschrecken, '
        'fliehen und suchen wir viel. Frag also gerade dann: Träume ich?',
    'Wähl ein Traumzeichen und prüfe heute jedes Mal, wenn es dir begegnet.',
    'Stell dir die Szene im Traum vor: das Zeichen, die Frage, die Antwort.',
  ),
  KlartraumTag(
    'Hellwach für fünf Minuten',
    'Klarträumen hat mit Aufmerksamkeit zu tun. Die kannst du auch am Tag '
        'üben.\n\n'
        'Setz dich hin und nimm nacheinander wahr: Was siehst du? Was hörst '
        'du? Was spürst du im Körper? Jeweils eine halbe Minute, dann von '
        'vorn.\n\n'
        'Diese Abfolge ist auch der Kern einer Einschlaftechnik, die SSILD '
        'heißt. Du lernst sie nächste Woche. Heute übst du nur das Hinsehen.',
    'Einmal fünf Minuten sehen, hören, spüren. Am besten draußen.',
    'Drei ruhige Runden im Bett, ohne etwas zu erwarten.',
  ),
  KlartraumTag(
    'Was die Forschung ehrlich sagt',
    'Realitätschecks allein haben in mehreren Untersuchungen wenig gebracht. '
        'Zwei Wochen nur prüfen half in einer Studie gar nicht.\n\n'
        'Zusammen mit dem kurzen Aufwachen in der Nacht und einem klaren '
        'Vorsatz sieht es besser aus. In einer australischen Studie hatten die '
        'Teilnehmer damit in etwa jeder sechsten Nacht einen Klartraum, vorher '
        'in etwa jeder elften.\n\n'
        'Die Checks sind also das Fundament. Das Haus bauen wir ab '
        'Woche drei.',
    'Fünf Checks, davon zwei bei einem Traumzeichen.',
    'Sag dir beim Einschlafen: Wenn ich träume, merke ich es.',
  ),
  KlartraumTag(
    'Zweiter Wochenblick',
    'Halbzeit für die Grundlagen. Schau in die Statistik: Ist deine Zahl der '
        'erinnerten Nächte gestiegen?\n\n'
        'Vielleicht hattest du schon einen Traum, in dem du kurz stutzig '
        'warst. Das nennt man einen Beinahe-Klartraum. Er ist ein sehr gutes '
        'Zeichen, auch wenn du weitergeträumt hast.\n\n'
        'Schreib solche Momente immer dazu. Sie zeigen dir, wo die Tür ist.',
    'Lies deine Träume der letzten sieben Tage hintereinander.',
    'Schlaf heute einfach. Eine Nacht Pause tut gut.',
  ),
  KlartraumTag(
    'Guter Schlaf zuerst',
    'Ohne genug Schlaf keine langen Träume. Klarträumen soll dir Kraft geben '
        'und keine nehmen.\n\n'
        'Halte feste Zeiten, dunkle und kühle Räume und lass Alkohol am Abend '
        'weg. Üb die nächsten Techniken nur in Nächten, nach denen du '
        'ausschlafen kannst, höchstens zwei- bis dreimal in der Woche.\n\n'
        'Eine kurze Grenze: Wenn du eine Psychose hattest oder oft nicht '
        'sicher bist, was wirklich ist, dann lass die Techniken weg und '
        'führe nur dein Traumtagebuch.',
    'Such dir den Tag aus, an dem du die erste Technik übst. Am besten vor '
        'einem freien Morgen.',
    'Leg dich zur gewohnten Zeit hin und lass das Handy weg.',
  ),
  KlartraumTag(
    'MILD: sich etwas vornehmen',
    'MILD kommt vom Schlafforscher Stephen LaBerge. Es nutzt etwas, das du '
        'jeden Tag tust: dir vornehmen, später an etwas zu denken.\n\n'
        'Dein Satz lautet: Wenn ich das nächste Mal träume, erinnere ich mich '
        'daran, dass ich träume. Sag ihn langsam und meine ihn. Stell dir dann '
        'deinen letzten Traum vor und sieh, wie du darin merkst: Ich träume.\n\n'
        'Satz und Bild wechseln sich ab, bis du einschläfst.',
    'Übe das Vornehmen: Beim nächsten blauen Auto denke ich an meinen Traum.',
    'MILD beim Einschlafen, die Anleitung steht unter Techniken.',
  ),
  KlartraumTag(
    'WBTB: kurz aufwachen',
    'WBTB heißt „wake back to bed“, aufwachen und wieder ins Bett. Du stellst '
        'den Wecker auf etwa fünf Stunden nach dem Einschlafen, bleibst kurz '
        'wach und legst dich wieder hin.\n\n'
        'In dieser Zeit frischst du deinen Vorsatz auf. Danach fällst du bald in '
        'einen Traum und nimmst ihn mit.\n\n'
        'Bleib nur so lange auf, bis dein Kopf klar ist. In der Studie gelang '
        'es denen häufiger, die danach innerhalb von zehn Minuten wieder '
        'eingeschlafen waren.',
    'Leg den Zettel mit deinem Satz und warme Socken bereit.',
    'Wenn du morgen ausschlafen kannst: Wecker auf fünf Stunden nach dem '
        'Einschlafen, leiser Ton.',
  ),
  KlartraumTag(
    'MILD und WBTB zusammen',
    'Jetzt kommen beide zusammen. Der Wecker klingelt nach fünf Stunden. Du '
        'erinnerst dich an deinen Traum, schreibst zwei Stichworte und legst '
        'dich wieder hin.\n\n'
        'Dann sagst du deinen Satz und gehst in Gedanken in den Traum zurück, '
        'aus dem du gerade kommst. Dort merkst du es.\n\n'
        'Das ist die am besten untersuchte Mischung. Klappt es nicht, ist nichts '
        'verloren: Auch dann erinnerst du dich morgens meist besser.',
    'Fünf Checks. Beim letzten sag dir den MILD-Satz dazu.',
    'Entweder heute oder an deinem nächsten freien Morgen: WBTB mit MILD.',
  ),
  KlartraumTag(
    'SSILD: sehen, hören, spüren',
    'SSILD entstand unter Übenden, nicht im Labor. In der großen Studie von '
        '2020 schnitt es ähnlich gut ab wie MILD.\n\n'
        'Nach dem Aufwachen in der Nacht liegst du bequem. Du schaust in das '
        'Dunkel hinter den Lidern. Dann lauschst du. Dann spürst du deinen '
        'Körper. Erst schnell im Wechsel, dann langsam. Danach drehst du dich in '
        'deine Schlaflage und lässt los.\n\n'
        'Diese Technik passt gut, wenn dir Sätze den Schlaf rauben.',
    'Übe den Wechsel zweimal am Tag im Sitzen.',
    'Wenn heute eine Übungsnacht ist, probier SSILD statt MILD.',
  ),
  KlartraumTag(
    'WILD: wach hinübergehen',
    'Manchmal bleibt der Geist wach, während der Körper einschläft. LaBerge '
        'nannte das WILD. In seinem Labor war es der seltenere Weg: Etwas mehr '
        'als ein Viertel der Klarträume begann so.\n\n'
        'Du liegst still, zählst deinen Atem und schaust zu, wie Bilder '
        'entstehen. Greif nicht nach ihnen. Irgendwann stehst du mitten '
        'darin.\n\n'
        'Dabei kann sich der Körper kurz schwer oder unbeweglich anfühlen. Das '
        'ist die Schlafstarre. Sie geht vorbei. Beweg einen Finger, dann die '
        'Hand, und du bist wach.',
    'Leg dich zehn Minuten hin und beobachte, was hinter den Lidern erscheint.',
    'WILD nur, wenn dich die Schlafstarre nicht ängstigt. Sonst bleib bei MILD.',
  ),
  KlartraumTag(
    'Dritter Wochenblick',
    'Welche Technik liegt dir? Die Statistik zeigt dir, wie viele Übungsnächte '
        'du hattest und wie viele davon klar waren.\n\n'
        'Nach ein paar Nächten sagt eine Zahl noch nicht viel. Achte mehr '
        'darauf, womit du gut schläfst und was dir Freude macht. Dabei bleibst '
        'du.\n\n'
        'Hattest du schon deinen ersten Klartraum? Dann schreib auf, was ihn '
        'ausgelöst hat.',
    'Entscheide dich für eine Technik für die nächsten sieben Tage.',
    'Eine Nacht ohne Übung.',
  ),
  KlartraumTag(
    'Ruhig bleiben, wenn es klappt',
    'Der erste Klartraum kann nach Sekunden vorbei sein, weil dich die Freude '
        'aufweckt. Das ist nicht schlimm.\n\n'
        'Atme ruhig weiter. Schau nicht starr auf einen Punkt. Reib im Traum '
        'die Hände aneinander und fass etwas an: eine Wand, Gras, Stoff. So '
        'bleibt deine Aufmerksamkeit in der Szene.\n\n'
        'Sag dir: Das ist ein Traum, und ich darf bleiben.',
    'Reib beim Realitätscheck die Hände und spür die Wärme.',
    'Stell dir vor, wie du im Traum ruhig stehen bleibst und dich umsiehst.',
  ),
  KlartraumTag(
    'Ein kleiner Auftrag',
    'Leg vorher fest, was du im Klartraum tun willst. Sonst stehst du da und '
        'weißt es nicht mehr.\n\n'
        'Fang klein an: eine Tür öffnen, eine Blume riechen, in einen Spiegel '
        'schauen. Bewusst sein und steuern sind zwei verschiedene Dinge. '
        'LaBerge fand, dass das eine ohne das andere vorkommt.\n\n'
        'Der erste Auftrag darf also heißen: Ich schaue mich nur um.',
    'Schreib deinen Auftrag in einem Satz auf.',
    'Bau den Auftrag in dein MILD-Bild ein.',
  ),
  KlartraumTag(
    'Das Signal aus dem Traum',
    'Am 12. April 1975 zeichnete der englische Psychologe Keith Hearne den '
        'Schlaf von Alan Worsley auf. Gegen acht Uhr morgens zeigte das Gerät '
        'Augenbewegungen, die kein Zufall waren: Es war genau die Folge, die '
        'beide verabredet hatten.\n\n'
        'Worsley wusste im Traum, dass er träumte, und winkte mit den Augen. '
        'Stephen LaBerge gelang wenige Jahre später an der Universität '
        'Stanford dasselbe.\n\n'
        'Seitdem ist klar: Klarträume sind echt und finden im Schlaf statt.',
    'Bewege die Augen langsam von links nach rechts, zweimal. Das ist jetzt '
        'auch dein Zeichen.',
    'Nimm dir vor, dieses Zeichen heute Nacht im Traum zu geben.',
  ),
  KlartraumTag(
    'Fragen statt befehlen',
    'Du kannst im Klartraum mit den Menschen sprechen, die dort sind. Frag: '
        'Wer bist du? Was willst du mir zeigen?\n\n'
        'Die Antworten sind oft überraschend, manchmal komisch, manchmal tief. '
        'Wer nur befiehlt, erlebt vor allem sich selbst. Wer fragt, wird '
        'beschenkt.\n\n'
        'Im tibetischen Buddhismus gibt es dafür einen alten Übungsweg, den '
        'Traumyoga. Dort geht es nicht um Abenteuer, sondern um Wachheit.',
    'Stell heute einem Menschen eine Frage, die du sonst nicht stellst.',
    'Nimm eine Frage mit in die Nacht.',
  ),
  KlartraumTag(
    'Wenn es dunkel wird',
    'Auch Albträume können zum Klartraum werden. Manche Klarträumer berichten, '
        'dass gerade die Angst sie wach im Traum macht.\n\n'
        'Dann hast du drei Möglichkeiten: Bleib stehen und frag die Gestalt, was '
        'sie braucht. Oder ruf Hilfe herbei. Oder wach auf. Alle drei sind '
        'richtig.\n\n'
        'Eine kleine Studie von 2006 fand, dass Menschen nach so einer Übung '
        'seltener Albträume hatten. Kommen sie sehr oft oder von einem '
        'schlimmen Erlebnis, hol dir fachliche Hilfe dazu.',
    'Schreib einen alten Albtraum mit einem neuen, guten Ende auf.',
    'Lies das neue Ende vor dem Einschlafen, mehr nicht.',
  ),
  KlartraumTag(
    'Fliegen und reisen',
    'Viele wollen zuerst fliegen. Das Beispiel in der Studie von 2020 handelt '
        'genau davon: Jemand merkt im Traum, dass sein Großvater längst '
        'gestorben ist, und beschließt, über die Landschaft zu fliegen.\n\n'
        'Erwarte es, statt dich anzustrengen. Lehn dich in die Luft wie in '
        'Wasser. Willst du an einen anderen Ort, dann öffne eine Tür und rechne '
        'fest damit, dass er dahinter liegt.\n\n'
        'Geht es nicht, dann schau dich um. Du bist wach in einem Traum. Das '
        'ist schon das Wunder.',
    'Stell dir einen Ort vor, an den du reisen willst. Geruch, Licht, Boden.',
    'Geh in Gedanken durch die Tür dorthin, bis du einschläfst.',
  ),
  KlartraumTag(
    'Vierter Wochenblick',
    'Vergleich deine Zahlen von heute mit der ersten Woche. Erinnerst du dich '
        'öfter? Sind deine Träume länger geworden?\n\n'
        'Vielleicht war kein Klartraum dabei. In der Studie ging es sehr vielen '
        'so, obwohl sie fleißig geübt hatten. Manche brauchen Monate.\n\n'
        'Was bleibt, ist dein Traumbuch. Es erzählt dir von dir, ob klar oder '
        'nicht.',
    'Lies deinen ersten und deinen letzten Traum nebeneinander.',
    'Schlaf ohne Aufgabe.',
  ),
  KlartraumTag(
    'Deine eigene Mischung',
    'Jetzt stellst du dir deinen Weg zusammen. Drei Dinge genügen: ein '
        'Morgenprotokoll, ein bis zwei bewusste Checks am Tag und eine '
        'Übungsnacht in der Woche.\n\n'
        'Lass weg, was dich müde macht. Behalt, worauf du dich freust.\n\n'
        'Klarträume kommen oft in Wellen. Eine stille Zeit heißt nicht, dass du '
        'es verlernt hast.',
    'Schreib deinen Plan in drei Zeilen auf.',
    'Stell deine Erinnerungen so ein, dass sie zu diesem Plan passen.',
  ),
  KlartraumTag(
    'Wach sein, Tag und Nacht',
    'Dreißig Tage lang hast du gefragt: Träume ich? Nebenbei ist noch etwas '
        'geschehen: Du hast auch am Tag öfter hingesehen.\n\n'
        'Das ist der Kern der alten Überlieferungen: Wer nachts aufwacht, wird '
        'auch am Tag wacher.\n\n'
        'Der Kurs bleibt offen. Du kannst jeden Tag noch einmal lesen oder ganz '
        'von vorn beginnen. Dein Protokoll läuft weiter.',
    'Bedank dich bei dir für dreißig Tage. Erzähl jemandem deinen schönsten '
        'Traum.',
    'Ein letzter Satz für die Nacht: Ich bin wach, auch wenn ich schlafe.',
  ),
];
