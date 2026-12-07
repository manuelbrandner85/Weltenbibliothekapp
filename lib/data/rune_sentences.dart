// What each rune of the Elder Futhark says in plain sentences: upright,
// reversed (null if the rune looks the same both ways) and one small step.

const runeSentences = <String, List<String?>>{
  'Fehu': [
    'Etwas Gutes kommt in Bewegung, zum Beispiel Geld, Kraft oder Zeit. Nutze es und lass es weiterfließen.',
    'Es geht gerade mehr hinaus, als hereinkommt. Schau in Ruhe, wo du etwas festhältst oder verlierst.',
    'Schreib drei Dinge auf, von denen du genug hast, und teil eines davon.',
  ],
  'Uruz': [
    'Du hast viel Kraft und kannst etwas Großes anpacken. Vertrau deinem Körper und fang an.',
    'Deine Kraft ist gerade gebremst, oder sie kommt als Ärger heraus. Geh es langsamer an.',
    'Beweg dich heute zwanzig Minuten so, wie es dir guttut.',
  ],
  'Thurisaz': [
    'Du stehst vor einer Schwelle. Schütz dich und überleg kurz, bevor du sie überschreitest.',
    'Du reagierst schneller, als dir lieb ist. Eine Pause verhindert einen unnötigen Streit.',
    'Zähl heute einmal bis zehn, bevor du auf etwas Ärgerliches antwortest.',
  ],
  'Ansuz': [
    'Ein Gespräch oder eine Nachricht bringt dich weiter. Hör gut zu und wähle deine Worte bewusst.',
    'Etwas wurde falsch verstanden oder nicht ganz ehrlich gesagt. Frag noch einmal nach.',
    'Führ ein Gespräch, das du aufgeschoben hast, oder schreib den ersten Satz dafür auf.',
  ],
  'Raidho': [
    'Du bist auf dem richtigen Weg. Such dir einen Rhythmus, den du halten kannst.',
    'Du trittst auf der Stelle oder läufst vor etwas davon. Prüf die Richtung, bevor du weitergehst.',
    'Plan die nächsten drei Schritte für eine Sache, die dir wichtig ist.',
  ],
  'Kenaz': [
    'Dir geht ein Licht auf. Du verstehst etwas, das lange unklar war.',
    'Dir fehlt gerade der Durchblick. Hol dir Rat oder schlaf eine Nacht darüber.',
    'Lerne heute zehn Minuten etwas, das dich neugierig macht.',
  ],
  'Gebo': [
    'Es geht um Geben und Nehmen. Gut ist es, wenn beide Seiten etwas davon haben.',
    null,
    'Schenk jemandem etwas Zeit, oder nimm eine Hilfe ohne schlechtes Gewissen an.',
  ],
  'Wunjo': [
    'Freude und gute Gemeinschaft sind nah. Erlaub dir, sie zu genießen.',
    'Die Freude ist gerade etwas versteckt, oder du fühlst dich außen vor. Geh einen Schritt auf jemanden zu.',
    'Verabrede dich mit einem Menschen, bei dem du lachen kannst.',
  ],
  'Hagalaz': [
    'Etwas kommt anders als geplant. Nach dem Schauer ist die Luft klarer, und du kannst neu ordnen.',
    null,
    'Schreib auf, was du nicht ändern kannst, und daneben eine Sache, die du ändern kannst.',
  ],
  'Nauthiz': [
    'Es ist gerade eng, und genau das zeigt dir, was du wirklich brauchst. Halte durch und bleib einfach.',
    'Du machst dir mehr Druck als nötig. Vielleicht ist schon genug da.',
    'Streich heute eine Aufgabe, die nicht wirklich nötig ist.',
  ],
  'Isa': [
    'Im Moment bewegt sich wenig. Nutze die Ruhe, um deine Kräfte zu sammeln.',
    null,
    'Mach heute eine Viertelstunde gar nichts, auch nicht am Handy.',
  ],
  'Jera': [
    'Was du gesät hast, reift. Alles braucht seine Zeit, und deine Mühe lohnt sich.',
    null,
    'Schau zurück: Schreib auf, was du in den letzten zwölf Monaten geschafft hast.',
  ],
  'Eihwaz': [
    'Du stehst fester, als du denkst. Ein Übergang gelingt, wenn du Schritt für Schritt gehst.',
    null,
    'Stell dich zwei Minuten barfuß hin und spür, wie der Boden dich trägt.',
  ],
  'Perthro': [
    'Noch ist nicht alles sichtbar. Lass dich überraschen und bleib offen.',
    'Etwas wird verschwiegen, oder du hoffst zu sehr auf den Zufall. Nimm die Sache selbst in die Hand.',
    'Probier heute eine Kleinigkeit aus, deren Ausgang du nicht kennst.',
  ],
  'Algiz': [
    'Du darfst dich schützen und Grenzen ziehen. Achte auf dein Gefühl, es warnt dich rechtzeitig.',
    'Du bist gerade dünnhäutig. Such dir einen sicheren Ort und Menschen, die dir guttun.',
    'Sag heute einmal freundlich Nein.',
  ],
  'Sowilo': [
    'Die Sonne scheint auf dein Vorhaben. Du hast Kraft und siehst klar.',
    null,
    'Geh heute zehn Minuten ins Tageslicht und nimm dir dabei ein Ziel vor.',
  ],
  'Tiwaz': [
    'Es geht um Mut und Gerechtigkeit. Steh für das ein, was dir richtig erscheint.',
    'Du kämpfst vielleicht für etwas, das dir gar nicht mehr wichtig ist. Spar dir deine Kraft.',
    'Halte heute ein Versprechen, das du dir selbst gegeben hast.',
  ],
  'Berkano': [
    'Etwas Neues wächst und braucht Pflege. Geh behutsam damit um.',
    'Das Wachsen stockt, oder zu Hause ist es angespannt. Kümmere dich zuerst um das Nächstliegende.',
    'Pfleg heute etwas Lebendiges: eine Pflanze, ein Tier oder dich selbst.',
  ],
  'Ehwaz': [
    'Zu zweit kommst du besser voran. Vertrauen macht den Weg leichter.',
    'Ihr zieht gerade in verschiedene Richtungen. Sprecht darüber, wohin jeder will.',
    'Frag einen vertrauten Menschen, wie du ihn unterstützen kannst.',
  ],
  'Mannaz': [
    'Du lernst dich durch andere besser kennen. Bitte um eine ehrliche Meinung.',
    'Du fühlst dich allein oder siehst dich gerade zu streng. Such wieder Kontakt.',
    'Schreib drei Eigenschaften auf, die andere an dir mögen.',
  ],
  'Laguz': [
    'Dein Gefühl kennt den Weg. Lass dich ein Stück treiben und hör nach innen.',
    'Die Gefühle schlagen gerade hohe Wellen. Halte dich an etwas Festes und Einfaches.',
    'Nimm ein Bad oder eine Dusche und spür bewusst das Wasser.',
  ],
  'Ingwaz': [
    'In dir reift etwas heran. Es muss noch nicht fertig sein.',
    null,
    'Schreib eine Idee auf und behalte sie bis nächste Woche für dich.',
  ],
  'Dagaz': [
    'Es wird hell nach einer dunkleren Zeit. Ein Durchbruch ist möglich.',
    null,
    'Mach heute eine Sache anders als sonst, und zwar gleich am Morgen oder am Abend.',
  ],
  'Othala': [
    'Es geht um Familie, Heimat und das, was du mitbekommen hast. Nimm das Gute davon mit.',
    'Eine alte Familienregel engt dich ein. Du darfst sie hinter dir lassen.',
    'Frag ein Familienmitglied nach einer alten Geschichte, oder schau dir ein altes Foto an.',
  ],
};

/// Tells what a place in a cast stands for.
const runePositionTexts = {
  'Heute': 'Das begleitet dich heute.',
  'Urd (Vergangenheit)': 'Das wirkt von früher nach.',
  'Verdandi (Gegenwart)': 'Das geschieht gerade.',
  'Skuld (Zukunft)': 'Das kann daraus werden.',
  'Wurzel der Frage': 'Darum geht es im Kern.',
  'Hindernis': 'Das steht dir im Weg oder ist zu viel geworden.',
  'Verborgener Einfluss': 'Das wirkt mit, ohne dass du es gleich merkst.',
  'Empfohlene Tat': 'Das hilft dir jetzt.',
  'Endergebnis': 'Darauf läuft es hinaus, wenn du so weitergehst.',
};
