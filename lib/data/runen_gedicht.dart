// The Old English rune poem in our own translation, one verse for each of the
// 24 runes, and what the rune may say about love and work. Checked against the
// text at en.wikisource.org (Dickins 1915).

class RunenVers {
  const RunenVers({
    required this.vers,
    this.hinweis = '',
    required this.liebe,
    required this.arbeit,
    required this.warnung,
  });

  final String vers;

  /// Where the old sources disagree or fall silent.
  final String hinweis;
  final String liebe;
  final String arbeit;
  final String warnung;
}

const runenGedichtUrl = 'https://en.wikisource.org/wiki/Rune_poems';
const runenliedUrl =
    'https://de.wikisource.org/wiki/Die_Edda_(Simrock_1876)/%C3%84ltere_Edda/H%C3%A2vam%C3%A2l';

/// By the name used in runeSentences.
const runenVerse = <String, RunenVers>{
  'Fehu': RunenVers(
    vers:
        'Besitz ist jedem Menschen ein Trost. Doch soll ihn jeder reichlich '
        'teilen, wenn er vor dem Herrn Ehre gewinnen will.',
    liebe:
        'Ihr habt genug füreinander. Großzügigkeit mit Zeit und Zuneigung '
        'tut euch gut.',
    arbeit:
        'Deine Mühe beginnt sich zu lohnen. Geh klug mit dem um, was '
        'hereinkommt.',
    warnung: 'Wer nur festhält, verliert die Freude am Besitz. Teile.',
  ),
  'Uruz': RunenVers(
    vers:
        'Der Auerochse ist trotzig und trägt gewaltige Hörner, ein sehr '
        'wildes Tier. Er kämpft mit den Hörnern, der berühmte Wanderer im '
        'Moor. Das ist ein mutiges Geschöpf.',
    hinweis:
        'In den nordischen Gedichten bedeutet derselbe Name etwas anderes, '
        'nämlich Schlacke oder Regen.',
    liebe:
        'Starke Gefühle und viel Lebenslust. Achte darauf, dass dein '
        'Gegenüber mitkommt.',
    arbeit: 'Du hast die Kraft für eine große Aufgabe. Teil sie dir ein.',
    warnung: 'Rohe Kraft macht auch kaputt. Geh nicht mit dem Kopf durch die Wand.',
  ),
  'Thurisaz': RunenVers(
    vers:
        'Der Dorn ist furchtbar scharf. Ihn zu fassen ist für jeden schlimm, '
        'und maßlos hart ist er zu jedem, der zwischen Dornen ruht.',
    hinweis:
        'In den nordischen Gedichten heißt die Rune nicht Dorn, sondern '
        'Riese.',
    liebe: 'Ein wunder Punkt wird berührt. Sprich ihn an, ohne zu stechen.',
    arbeit: 'Es gibt Widerstand. Prüf die Sache genau, bevor du weitergehst.',
    warnung: 'Greif nicht in einen Streit, der nicht deiner ist.',
  ),
  'Ansuz': RunenVers(
    vers:
        'Der Mund ist der Ursprung aller Sprache, eine Stütze der Weisheit '
        'und ein Trost für die Klugen, für jeden Edlen Segen und Zuversicht.',
    hinweis:
        'Das Gedicht versteht den Namen als Mund. Das isländische Gedicht '
        'meint Odin, und auch der alte Name bedeutet wohl Gott.',
    liebe: 'Redet miteinander. Ein offener Satz hilft mehr als langes Schweigen.',
    arbeit: 'Ein Gespräch, eine Nachricht oder ein guter Rat bringt dich weiter.',
    warnung: 'Achte auf schöne Worte, hinter denen nichts steht.',
  ),
  'Raidho': RunenVers(
    vers:
        'Reiten ist in der Halle für jeden Krieger leicht. Sehr mühsam ist '
        'es für den, der hoch auf einem kräftigen Pferd über die langen Wege '
        'zieht.',
    liebe: 'Ihr seid zusammen unterwegs. Sprecht ab, wohin und wie schnell.',
    arbeit: 'Ein Wechsel, eine Reise oder ein neuer Ablauf steht an.',
    warnung: 'Darüber reden ist leichter, als es zu tun. Plan die Mühe mit ein.',
  ),
  'Kenaz': RunenVers(
    vers:
        'Die Fackel kennt jeder Lebende an ihrem Feuer. Hell und klar brennt '
        'sie meist dort, wo die Edlen drinnen ruhen.',
    hinweis: 'In den nordischen Gedichten bedeutet der Name Geschwür statt Fackel.',
    liebe: 'Wärme und Anziehung. Zeig, was dir gefällt.',
    arbeit:
        'Du lernst schnell und hast gute Einfälle. Mach etwas mit deinen '
        'Händen daraus.',
    warnung: 'Was wärmt, kann auch verbrennen. Übertreib es nicht.',
  ),
  'Gebo': RunenVers(
    vers:
        'Die Gabe ist den Menschen Schmuck und Lob, Halt und Ehre. Jedem '
        'Verstoßenen, der sonst nichts hat, ist sie Hilfe und '
        'Lebensunterhalt.',
    hinweis:
        'Aus dem Norden ist für diese Rune keine Strophe überliefert. Das '
        'jüngere Alphabet dort kannte sie nicht mehr.',
    liebe: 'Geben und Nehmen sind im Gleichgewicht, oder sie wollen es werden.',
    arbeit: 'Eine faire Zusammenarbeit oder ein Angebot, das beiden nützt.',
    warnung: 'Ein Geschenk kann auch verpflichten. Frag, was erwartet wird.',
  ),
  'Wunjo': RunenVers(
    vers:
        'Freude hat, wer wenig Leid kennt, weder Schmerz noch Sorge, und wer '
        'selbst Wohlergehen und Glück hat und dazu den Schutz fester Häuser.',
    hinweis: 'Auch für diese Rune gibt es aus dem Norden keine Strophe.',
    liebe: 'Leichtigkeit und Lachen. Genießt, was gerade schön ist.',
    arbeit: 'Gute Stimmung im Team. Ein Wunsch kann sich erfüllen.',
    warnung: 'Freude braucht Pflege. Nimm sie nicht als selbstverständlich.',
  ),
  'Hagalaz': RunenVers(
    vers:
        'Hagel ist das weißeste der Körner. Er wirbelt aus der Himmelsluft '
        'herab, Windschauer rollen ihn umher, danach wird er zu Wasser.',
    liebe:
        'Ein Streit oder eine Überraschung rüttelt euch auf. Danach ist die '
        'Luft klarer.',
    arbeit: 'Ein Plan wird durchkreuzt. Rette das Wichtige und ordne neu.',
    warnung: 'Kämpf nicht gegen das Wetter. Such dir erst einmal ein Dach.',
  ),
  'Nauthiz': RunenVers(
    vers:
        'Not liegt eng auf der Brust. Und doch wird sie den Menschenkindern '
        'oft zur Hilfe und zum Heil, wenn sie rechtzeitig auf sie hören.',
    liebe: 'Etwas fehlt dir. Sag es, bevor Groll daraus wird.',
    arbeit: 'Geld, Zeit oder Hilfe ist knapp. Beschränk dich auf das Nötige.',
    warnung:
        'Hör auf das enge Gefühl in der Brust. Es sagt dir früh, was nicht '
        'stimmt.',
  ),
  'Isa': RunenVers(
    vers:
        'Eis ist überaus kalt und maßlos glatt. Es glitzert klar wie Glas, '
        'Edelsteinen gleich, ein Boden aus Frost gemacht, schön anzusehen.',
    liebe: 'Zwischen euch ist es gerade kühl oder still. Dränge nicht.',
    arbeit: 'Es geht nicht voran. Nutz die Pause zum Nachdenken.',
    warnung: 'Was glänzt, kann rutschig sein. Geh langsam.',
  ),
  'Jera': RunenVers(
    vers:
        'Das gute Jahr ist die Hoffnung der Menschen, wenn Gott, der heilige '
        'König des Himmels, die Erde helle Früchte schenken lässt, für '
        'Reiche und Arme.',
    liebe: 'Was ihr lange gepflegt habt, trägt jetzt Früchte.',
    arbeit: 'Geduldige Arbeit zahlt sich aus, aber zu ihrer Zeit.',
    warnung: 'Man kann eine Ernte nicht beschleunigen. Bleib dran und warte.',
  ),
  'Eihwaz': RunenVers(
    vers:
        'Die Eibe ist außen ein rauer Baum, hart und fest in der Erde, ein '
        'Hüter des Feuers, von Wurzeln getragen, eine Freude auf dem eigenen '
        'Land.',
    hinweis: 'Welchen Laut diese Rune einmal hatte, ist bis heute unklar.',
    liebe: 'Hinter einer rauen Schale steckt Treue. Gib Vertrauen Zeit.',
    arbeit: 'Du bist zäher, als du denkst. Bleib bei der Sache.',
    warnung: 'Verwechsle Ausdauer nicht mit Starrsinn.',
  ),
  'Perthro': RunenVers(
    vers:
        'Peorth ist immer Spiel und Lachen unter den Stolzen, wo Krieger in '
        'der Bierhalle fröhlich beisammensitzen.',
    hinweis:
        'Was das Wort bedeutet, weiß niemand sicher. Der Würfelbecher ist '
        'nur eine Vermutung.',
    liebe: 'Es ist noch offen, was daraus wird. Das darf auch Spaß machen.',
    arbeit: 'Ein Stück Glück gehört dazu. Setz nur ein, was du verlieren kannst.',
    warnung:
        'Nicht alles lässt sich planen. Und nicht jedes Spiel musst du '
        'mitspielen.',
  ),
  'Algiz': RunenVers(
    vers:
        'Das Schneidegras wächst meist im Moor, es gedeiht im Wasser. Es '
        'verwundet schlimm und färbt jeden mit Blut, der danach greift.',
    hinweis:
        'Das Gedicht spricht von einem scharfen Riedgras. Die Deutung als '
        'Elch und als Schutzzeichen ist jünger.',
    liebe: 'Du darfst eine Grenze ziehen. Wer dich mag, achtet sie.',
    arbeit: 'Sichere dich ab, lies das Kleingedruckte und hol dir Rückhalt.',
    warnung: 'Schutz ist gut. Pass nur auf, dass du niemanden damit verletzt.',
  ),
  'Sowilo': RunenVers(
    vers:
        'Die Sonne ist den Seeleuten immer eine Hoffnung, wenn sie über das '
        'Bad der Fische fahren, bis das Meerpferd sie an Land bringt.',
    hinweis: 'Mit dem Meerpferd meint der Dichter das Schiff.',
    liebe: 'Klarheit und Wärme. Du siehst, woran du bist.',
    arbeit: 'Du kennst dein Ziel und hast die Kraft dafür.',
    warnung: 'Auch die Sonne blendet. Schau, wen du im Erfolg übersiehst.',
  ),
  'Tiwaz': RunenVers(
    vers:
        'Tir ist eines der Zeichen. Es hält den Edlen gut die Treue, ist '
        'immer auf seiner Bahn über den Nebeln der Nacht und lässt niemanden '
        'im Stich.',
    hinweis:
        'Hier ist wohl ein Stern gemeint. Die nordischen Gedichte sprechen '
        'vom Gott Tyr.',
    liebe: 'Treue und Aufrichtigkeit. Steh zu deinem Wort.',
    arbeit: 'Tu das Richtige, auch wenn es Mut kostet.',
    warnung: 'Recht haben ist nicht alles. Prüf, was der Kampf dich kostet.',
  ),
  'Berkano': RunenVers(
    vers:
        'Die Birke trägt keine Früchte und treibt doch Zweige ohne Samen. '
        'Ihre Äste sind prächtig, hoch in der Krone ist sie schön '
        'geschmückt, voller Laub ragt sie in die Luft.',
    hinweis: 'Manche Forscher meinen, die Strophe beschreibe eher eine Pappel.',
    liebe: 'Etwas Zartes wächst. Geh fürsorglich damit um, auch mit dir.',
    arbeit: 'Ein neues Vorhaben braucht Schutz und Geduld.',
    warnung: 'Zu viel Fürsorge nimmt anderen die Luft.',
  ),
  'Ehwaz': RunenVers(
    vers:
        'Das Pferd ist vor den Edlen die Freude der Fürsten, ein Ross, stolz '
        'auf seine Hufe, wenn reiche Männer zu Pferd darüber reden. Den '
        'Rastlosen ist es immer ein Trost.',
    liebe: 'Vertrauen zwischen zweien, die sich gut kennen.',
    arbeit: 'Gute Zusammenarbeit bringt dich schneller ans Ziel.',
    warnung: 'Treib niemanden an, der eine Pause braucht. Auch dich nicht.',
  ),
  'Mannaz': RunenVers(
    vers:
        'Der Mensch ist in seiner Freude den Verwandten lieb. Und doch muss '
        'jeder den anderen einmal verlassen, weil der Herr das arme Fleisch '
        'der Erde übergeben will.',
    liebe: 'Sei du selbst und lass den anderen anders sein.',
    arbeit: 'Hol dir Hilfe und biete deine an. Allein wird es schwerer.',
    warnung: 'Wir haben nicht ewig Zeit miteinander. Verschieb das Wichtige nicht.',
  ),
  'Laguz': RunenVers(
    vers:
        'Das Wasser erscheint den Menschen endlos, wenn sie sich auf ein '
        'schwankendes Boot wagen müssen, die Wellen sie erschrecken und das '
        'Meerpferd den Zügel nicht achtet.',
    liebe: 'Die Gefühle gehen hoch. Lass sie fließen, aber bleib im Boot.',
    arbeit: 'Folge deinem Gespür und prüf trotzdem die Zahlen.',
    warnung: 'Nicht alles lässt sich lenken. Warte, bis die Wellen kleiner werden.',
  ),
  'Ingwaz': RunenVers(
    vers:
        'Ing wurde zuerst bei den Ostdänen von Menschen gesehen, bis er '
        'ostwärts über die Wellen zog. Sein Wagen folgte ihm. So nannten die '
        'Heardinge diesen Helden.',
    hinweis:
        'Wer Ing war, erzählt die Strophe nicht. Viele Forscher sehen in ihm '
        'den Gott Freyr.',
    liebe: 'Ein ruhiger, guter Boden für Nähe. Gebt euch Zeit.',
    arbeit: 'Etwas ist fertig und wartet auf den richtigen Moment.',
    warnung: 'Wer zu lange wartet, verpasst den Anfang.',
  ),
  'Dagaz': RunenVers(
    vers:
        'Der Tag ist ein Bote des Herrn, den Menschen lieb, das herrliche '
        'Licht des Schöpfers, Freude und Hoffnung für Reiche und Arme, allen '
        'ein Nutzen.',
    liebe: 'Ein neuer Morgen. Nach einer schweren Zeit wird es heller.',
    arbeit: 'Ein Durchbruch oder ein klarer Blick auf die Sache.',
    warnung: 'Nach der Einsicht kommt die Arbeit. Fang heute an.',
  ),
  'Othala': RunenVers(
    vers:
        'Die Heimat ist jedem Menschen überaus lieb, wenn er dort in seinem '
        'Haus nach Recht und Anstand leben kann und es ihm gut geht.',
    liebe: 'Zuhause, Familie und das, was ihr von dort mitbringt.',
    arbeit: 'Bau auf das, was du gelernt und geerbt hast.',
    warnung: 'Nicht alles Überlieferte passt noch zu dir. Du darfst auswählen.',
  ),
};

/// First verses of Odin's rune song, Karl Simrock's translation of 1851.
const odinsRunenlied =
    'Ich weiß, daß ich hing am windigen Baum\n'
    'Neun lange Nächte,\n'
    'Vom Sper verwundet, dem Odhin geweiht,\n'
    'Mir selber ich selbst,\n'
    'Am Ast des Baums, dem man nicht ansehn kann\n'
    'Aus welcher Wurzel er sproß.\n'
    '\n'
    'Sie boten mir nicht Brot noch Meth;\n'
    'Da neigt\' ich mich nieder\n'
    'Auf Runen sinnend, lernte sie seufzend:\n'
    'Endlich fiel ich zur Erde.\n'
    '\n'
    'Hauptlieder neun lernt ich von dem weisen Sohn\n'
    'Bölthorns, des Vaters Bestlas,\n'
    'Und trank einen Trunk des theuern Meths\n'
    'Aus Odhrörir geschöpft.\n'
    '\n'
    'Zu gedeihen begann ich und begann zu denken,\n'
    'Wuchs und fühlte mich wohl.\n'
    'Wort aus dem Wort verlieh mir das Wort,\n'
    'Werk aus dem Werk verlieh mir das Werk.\n'
    '\n'
    'Runen wirst du finden und Rathstäbe,\n'
    'Sehr starke Stäbe,\n'
    'Sehr mächtige Stäbe.\n'
    'Erzredner ersann sie, Götter schufen sie,\n'
    'Sie ritzte der hehrste der Herscher.';
