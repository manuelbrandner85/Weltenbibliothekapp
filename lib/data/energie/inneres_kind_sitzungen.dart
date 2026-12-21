// Guided written dialogues: ten with the inner child, four with the shadow.
// Written for this app. They ask, they never explain anybody.

import '../../services/energie/fruehere_leben_reise.dart';
import '../../services/energie/inneres_kind_gespraech.dart';

const inneresKindSitzungen = [
  Sitzung(
    id: 'wiedersehen',
    titel: 'Das erste Wiedersehen',
    kurz: 'Du triffst dich selbst, so wie du als Kind warst.',
    bedeutet: 'Du hast heute hingesehen, ohne etwas ändern zu wollen. Mehr '
        'braucht ein erstes Treffen nicht.',
    heute: 'Such ein Kinderfoto von dir und stell es für eine Woche dorthin, '
        'wo du es morgens siehst.',
    fragen: [
      DialogFrage(
          'a',
          'Stell dir vor, die Tür geht auf und das Kind, das du warst, kommt '
              'herein. Wie alt ist es?',
          tipp: 'Nimm die erste Zahl, die dir einfällt.'),
      DialogFrage('b', 'Wie sieht es aus? Was hat es an, wie steht es da?'),
      DialogFrage('c', 'Wie schaut es dich an?', wahl: [
        ReiseWahl('Neugierig oder froh', 'froh'),
        ReiseWahl('Scheu, es bleibt an der Tür', 'scheu'),
        ReiseWahl('Trotzig oder beleidigt', 'trotz'),
      ]),
      DialogFrage('froh', 'Es will dir etwas zeigen. Was ist es?', weiter: 'd'),
      DialogFrage(
          'scheu', 'Was könntest du tun, damit es sich ein Stück näher traut?',
          tipp: 'Oft hilft es, sich hinzusetzen und nichts zu verlangen.',
          weiter: 'd'),
      DialogFrage(
          'trotz',
          'Es findet, dass du dich lange nicht gemeldet hast. Was sagst du '
              'dazu?',
          weiter: 'd'),
      DialogFrage('d', 'Was mochte dieses Kind am liebsten auf der Welt?'),
      DialogFrage('e', 'Was hat es damals gebraucht und zu selten bekommen?'),
      DialogFrage('f', 'Sag ihm zum Abschied einen Satz, der stimmt.',
          tipp: 'Zum Beispiel: Ich komme wieder.', ende: true),
    ],
  ),
  Sitzung(
    id: 'angst',
    titel: 'Die Angst im Dunkeln',
    kurz: 'Was dich früher erschreckte und wer dich heute beruhigt.',
    schwer: true,
    bedeutet: 'Die Angst wollte dich schützen. Heute kannst du ihr sagen, dass '
        'jemand Erwachsenes da ist, nämlich du.',
    heute: 'Leg abends eine Hand auf dein Herz und sag leise: Ich bin da. Atme '
        'dabei dreimal ruhig und lass das Ausatmen länger werden.',
    fragen: [
      DialogFrage('a', 'Wovor hattest du als Kind Angst?'),
      DialogFrage('b', 'Was hast du damals gemacht, wenn die Angst kam?'),
      DialogFrage('c', 'War jemand da?', wahl: [
        ReiseWahl('Ja, jemand hat mich getröstet', 'ja'),
        ReiseWahl('Nein, ich war damit allein', 'nein'),
        ReiseWahl('Die Angst hatte mit einem Menschen zu tun', 'mensch'),
      ]),
      DialogFrage('ja', 'Wie genau hat dieser Mensch dich getröstet?',
          weiter: 'd'),
      DialogFrage(
          'nein',
          'Geh in Gedanken in dieses Zimmer. Setz dich zu dem Kind. Was tust '
              'du als Erstes?',
          weiter: 'd'),
      DialogFrage(
          'mensch',
          'Du musst hier nichts beschreiben. Schreib nur, was dieses Kind '
              'hätte hören müssen.',
          tipp: 'Zum Beispiel: Du bist nicht schuld.',
          weiter: 'd'),
      DialogFrage('d', 'Wo in deinem Leben heute fühlt es sich ähnlich an?'),
      DialogFrage('e',
          'Was kannst du heute, was das Kind damals noch nicht konnte?',
          ende: true),
    ],
  ),
  Sitzung(
    id: 'gehoert',
    titel: 'Keiner hört zu',
    kurz: 'Für alle, die früh gelernt haben, still zu sein.',
    bedeutet: 'Wer lange nicht gehört wurde, redet vielleicht sehr viel oder '
        'gar nicht. Beides kann ein Rest von damals sein.',
    heute: 'Sag heute einem Menschen einen Satz, der mit „Ich möchte“ beginnt.',
    fragen: [
      DialogFrage(
          'a',
          'Erinnere dich an einen Moment, in dem du etwas sagen wolltest und '
              'niemand zuhörte. Was wolltest du sagen?'),
      DialogFrage('b', 'Was hast du daraus gelernt?', wahl: [
        ReiseWahl('Lieber still sein', 'still'),
        ReiseWahl('Lauter werden', 'laut'),
        ReiseWahl('Es für mich behalten und lächeln', 'laecheln'),
      ]),
      DialogFrage('still', 'Wo schweigst du heute noch, obwohl du etwas weißt?',
          weiter: 'c'),
      DialogFrage(
          'laut',
          'Wann wirst du heute noch laut, und was würdest du eigentlich gern '
              'leise sagen?',
          weiter: 'c'),
      DialogFrage('laecheln', 'Was steht hinter dem Lächeln?', weiter: 'c'),
      DialogFrage(
          'c',
          'Jetzt hörst du zu. Lass das Kind reden, ohne es zu verbessern. Was '
              'sagt es?'),
      DialogFrage(
          'd',
          'Antworte ihm mit einem Satz, der mit „Ich habe gehört, dass“ '
              'beginnt.',
          ende: true),
    ],
  ),
  Sitzung(
    id: 'brav',
    titel: 'Das brave Kind',
    kurz: 'Wenn Liebe an Leistung hing.',
    bedeutet: 'Fleiß ist eine schöne Kraft. Er muss nur nicht mehr beweisen, '
        'dass du da sein darfst.',
    heute: 'Lass heute eine Sache absichtlich halb gut. Schau, was passiert.',
    fragen: [
      DialogFrage('a', 'Wofür wurdest du als Kind gelobt?'),
      DialogFrage('b', 'Und was passierte, wenn du es nicht geschafft hast?'),
      DialogFrage('c', 'Welcher Satz sitzt noch in dir?', wahl: [
        ReiseWahl('Ich muss besser sein', 'besser'),
        ReiseWahl('Ich darf keine Fehler machen', 'fehler'),
        ReiseWahl('Ich darf niemandem zur Last fallen', 'last'),
      ]),
      DialogFrage('besser', 'Besser als wer? Und wann wäre es genug?',
          weiter: 'd'),
      DialogFrage('fehler',
          'Erzähl dem Kind von einem Fehler, aus dem etwas Gutes wurde.',
          weiter: 'd'),
      DialogFrage(
          'last',
          'Wem würdest du sofort helfen, wenn er dich fragte? Warum glaubst '
              'du, dass andere das bei dir nicht wollen?',
          weiter: 'd'),
      DialogFrage('d', 'Wer bist du, wenn du gar nichts leistest?',
          tipp: 'Denk an einen Sonntag ohne Plan.'),
      DialogFrage('e',
          'Schreib dem Kind ein Lob, das nichts mit Können zu tun hat.',
          ende: true),
    ],
  ),
  Sitzung(
    id: 'wut',
    titel: 'Die Wut, die nicht sein durfte',
    kurz: 'Wut zeigt, wo etwas zu weit ging.',
    bedeutet: 'Wut ist ein Wächter. Du musst ihr nicht alles erlauben, aber du '
        'darfst fragen, was sie bewacht.',
    heute: 'Schüttel zwei Minuten Arme und Beine aus oder geh schnell um den '
        'Block. Danach schreib auf, was du eigentlich willst.',
    fragen: [
      DialogFrage('a', 'Durftest du als Kind wütend sein? Was geschah dann?'),
      DialogFrage('b', 'Wohin ist die Wut gegangen?', wahl: [
        ReiseWahl('Nach innen, gegen mich', 'innen'),
        ReiseWahl('Nach außen, sie bricht manchmal heraus', 'aussen'),
        ReiseWahl('Ich spüre sie kaum', 'weg'),
      ]),
      DialogFrage(
          'innen',
          'Was sagst du zu dir selbst, wenn du wütend bist? Würdest du so mit '
              'einem Kind reden?',
          weiter: 'c'),
      DialogFrage(
          'aussen',
          'Was passiert kurz davor in deinem Körper? Woran könntest du es '
              'früher merken?',
          weiter: 'c'),
      DialogFrage('weg',
          'Wo in deinem Körper wird es eng, wenn dir jemand Unrecht tut?',
          weiter: 'c'),
      DialogFrage(
          'c',
          'Lass die Wut einen Satz sagen. Er beginnt mit „Es ist nicht in '
              'Ordnung, dass“.'),
      DialogFrage(
          'd',
          'Was würde das Kind schützen, wenn du es heute entscheiden '
              'könntest?',
          ende: true),
    ],
  ),
  Sitzung(
    id: 'allein',
    titel: 'Allein gelassen',
    kurz: 'Für das Kind, das am Fenster gewartet hat.',
    schwer: true,
    bedeutet: 'Das Warten von damals fühlt sich heute manchmal größer an, als '
        'der Anlass ist. Es ist alt, und es darf getröstet werden.',
    heute: 'Schreib einem Menschen, der dir guttut, eine kurze Nachricht. Du '
        'brauchst keinen Grund.',
    fragen: [
      DialogFrage('a', 'Auf wen oder worauf hast du als Kind gewartet?'),
      DialogFrage('b', 'Was hast du dir damals erklärt, warum niemand kam?'),
      DialogFrage('c', 'Hast du gedacht, es liegt an dir?', wahl: [
        ReiseWahl('Ja', 'ja'),
        ReiseWahl('Nein, ich war eher traurig oder wütend', 'nein'),
      ]),
      DialogFrage('ja', 'Schreib dem Kind, warum es nicht an ihm lag.',
          tipp: 'Viele Kinder suchen den Fehler bei sich.', weiter: 'd'),
      DialogFrage('nein', 'Was hätte an diesem Tag geholfen?', weiter: 'd'),
      DialogFrage(
          'd',
          'Setz dich neben das Kind ans Fenster. Was macht ihr, bis es dunkel '
              'wird?'),
      DialogFrage(
          'e', 'Wer ist heute für dich da? Nenne auch die kleinen Dinge.',
          tipp: 'Ein Nachbar, ein Tier, eine Stimme am Telefon.', ende: true),
    ],
  ),
  Sitzung(
    id: 'scham',
    titel: 'Wenn du im Boden versinken willst',
    kurz: 'Scham wird kleiner, wenn sie freundlich angesehen wird.',
    schwer: true,
    bedeutet: 'Scham sagt: Ich bin falsch. Oft war nur eine Lage zu groß für '
        'ein Kind.',
    heute: 'Erzähl jemandem, dem du vertraust, eine kleine peinliche '
        'Geschichte. Oft kommt eine zurück.',
    fragen: [
      DialogFrage(
          'a',
          'Denk an einen Moment als Kind, in dem du dich geschämt hast. '
              'Schreib nur so viel, wie du magst.'),
      DialogFrage('b', 'Wer hat zugesehen?', wahl: [
        ReiseWahl('Andere Kinder', 'kinder'),
        ReiseWahl('Erwachsene', 'gross'),
        ReiseWahl('Niemand, nur ich weiß es', 'ich'),
      ]),
      DialogFrage(
          'kinder',
          'Was hättest du dir gewünscht, dass ein Freund in diesem Moment '
              'tut?',
          weiter: 'c'),
      DialogFrage(
          'gross', 'Was hätte ein guter Erwachsener stattdessen gesagt?',
          weiter: 'c'),
      DialogFrage(
          'ich',
          'Wie wäre es, wenn das Geheimnis hier auf dem Papier bleiben darf '
              'und du es nicht mehr tragen musst?',
          weiter: 'c'),
      DialogFrage(
          'c',
          'Wenn dir ein Kind von acht Jahren genau das erzählen würde: Was '
              'würdest du antworten?'),
      DialogFrage('d',
          'Lies deine Antwort noch einmal. Was davon gilt auch für dich?',
          ende: true),
    ],
  ),
  Sitzung(
    id: 'spiel',
    titel: 'Was hat dir Spaß gemacht?',
    kurz: 'Eine leichte Sitzung über Freude und Unsinn.',
    bedeutet: 'Freude ist kein Lohn für erledigte Arbeit. Sie ist der Ort, an '
        'dem das Kind in dir wohnt.',
    heute: 'Mach heute zehn Minuten lang genau das, was du als Kind geliebt '
        'hast. Oder das, was ihm am nächsten kommt.',
    fragen: [
      DialogFrage('a',
          'Was konntest du stundenlang machen, ohne auf die Uhr zu sehen?'),
      DialogFrage(
          'b', 'Wo war das? Beschreib den Ort mit Geruch und Geräusch.'),
      DialogFrage('c', 'Wann hast du damit aufgehört?', wahl: [
        ReiseWahl('Ich habe nie ganz aufgehört', 'nie'),
        ReiseWahl('Es schlief einfach ein', 'schlaf'),
        ReiseWahl('Jemand fand es albern', 'albern'),
      ]),
      DialogFrage('nie', 'Wie sieht es heute aus? Was gibt es dir?',
          weiter: 'd'),
      DialogFrage('schlaf', 'Was kam an seine Stelle?', weiter: 'd'),
      DialogFrage('albern', 'Was möchtest du diesem Menschen heute dazu sagen?',
          weiter: 'd'),
      DialogFrage(
          'd',
          'Das Kind darf einen Nachmittag für dich planen. Was steht auf der '
              'Liste?'),
      DialogFrage('e', 'Welcher Punkt davon geht diese Woche wirklich?',
          ende: true),
    ],
  ),
  Sitzung(
    id: 'abschied',
    titel: 'Ein früher Abschied',
    kurz: 'Für Menschen, Tiere und Orte, die zu früh gingen.',
    schwer: true,
    bedeutet: 'Trauer hört nicht auf, weil Zeit vergeht. Sie kann leichter '
        'werden, wenn sie einen Platz bekommt.',
    heute: 'Zünde eine Kerze an, stell sie sicher hin und nenne den Namen '
        'laut.',
    fragen: [
      DialogFrage('a', 'Wen oder was hast du als Kind verloren?'),
      DialogFrage('b', 'Konntest du dich verabschieden?', wahl: [
        ReiseWahl('Ja', 'ja'),
        ReiseWahl('Nein, es ging zu schnell', 'nein'),
        ReiseWahl('Man hat mir nichts erklärt', 'stumm'),
      ]),
      DialogFrage('ja', 'Was ist dir von diesem Abschied geblieben?',
          weiter: 'c'),
      DialogFrage('nein', 'Schreib jetzt, was du gern noch gesagt hättest.',
          weiter: 'c'),
      DialogFrage(
          'stumm',
          'Erklär es dem Kind mit einfachen, wahren Worten. So, wie du es '
              'gebraucht hättest.',
          weiter: 'c'),
      DialogFrage('c', 'Erzähl eine schöne Erinnerung. Eine kleine genügt.'),
      DialogFrage(
          'd',
          'Was hast du von diesem Menschen, Tier oder Ort bis heute '
              'behalten?',
          ende: true),
    ],
  ),
  Sitzung(
    id: 'nein',
    titel: 'Nein sagen dürfen',
    kurz: 'Wo deine Grenze liegt und wer sie zuerst übersah.',
    bedeutet: 'Ein Nein zu anderen ist oft ein Ja zu dir. Es muss nicht laut '
        'sein, um zu gelten.',
    heute: 'Antworte heute auf eine Bitte mit: Ich sage dir morgen Bescheid.',
    fragen: [
      DialogFrage('a',
          'Was musstest du als Kind mitmachen, obwohl du nicht wolltest?',
          tipp: 'Auch Kleines zählt: Küsschen geben, aufessen, teilen.'),
      DialogFrage('b', 'Was fällt dir heute am schwersten?', wahl: [
        ReiseWahl('Nein sagen zur Familie', 'familie'),
        ReiseWahl('Nein sagen bei der Arbeit', 'arbeit'),
        ReiseWahl('Überhaupt zu merken, dass ich nicht will', 'merken'),
      ]),
      DialogFrage(
          'familie',
          'Was befürchtest du, wenn du Nein sagst? Ist das schon einmal so '
              'gekommen?',
          weiter: 'c'),
      DialogFrage(
          'arbeit',
          'Was würdest du einer Kollegin raten, die in deiner Lage ist?',
          weiter: 'c'),
      DialogFrage(
          'merken',
          'Denk an ein Ja, das du bereut hast. Was hat dein Körper damals '
              'schon gewusst?',
          weiter: 'c'),
      DialogFrage(
          'c',
          'Stell dich vor das Kind. Sag an seiner Stelle Nein. Welche Worte '
              'nimmst du?'),
      DialogFrage('d', 'Welche Grenze möchtest du diese Woche üben?',
          ende: true),
    ],
  ),
  Sitzung(
    id: 'spiegel',
    titel: 'Was mich an anderen stört',
    kurz: 'Der Schatten zeigt sich zuerst bei den anderen.',
    schatten: true,
    bedeutet: 'Nicht alles, was dich ärgert, ist dein eigenes Thema. Aber wo '
        'der Ärger größer ist als der Anlass, lohnt sich der Blick nach innen.',
    heute: 'Wenn du dich heute über jemanden aufregst, frag leise: Wo kenne '
        'ich das von mir?',
    fragen: [
      DialogFrage('a',
          'Welche Eigenschaft bringt dich bei anderen sofort auf die Palme?'),
      DialogFrage('b', 'Wer fällt dir dazu ein? Was macht er oder sie genau?',
          tipp: 'Ein Vorname oder ein Buchstabe genügt.'),
      DialogFrage('c', 'Kennst du das auch von dir?', wahl: [
        ReiseWahl('Ja, leider', 'ja'),
        ReiseWahl('Nein, ich bin das Gegenteil', 'gegen'),
        ReiseWahl('Ich würde es mir nie erlauben', 'nie'),
      ]),
      DialogFrage('ja',
          'Wann zeigt es sich bei dir? Was brauchst du in diesem Moment?',
          weiter: 'd'),
      DialogFrage('gegen', 'Was kostet es dich, immer das Gegenteil zu sein?',
          weiter: 'd'),
      DialogFrage(
          'nie',
          'Was würde passieren, wenn du es dir einmal erlaubst, nur ein '
              'wenig?',
          weiter: 'd'),
      DialogFrage(
          'd',
          'Welche gute Kraft steckt in dieser Eigenschaft, wenn man sie klein '
              'dosiert?',
          tipp: 'In Sturheit steckt Treue. In Lautstärke steckt Mut.',
          ende: true),
    ],
  ),
  Sitzung(
    id: 'neid',
    titel: 'Neid als Wegweiser',
    kurz: 'Er zeigt ziemlich genau, was dir fehlt.',
    schatten: true,
    bedeutet: 'Hinter Neid steht oft ein Wunsch, der sich nicht traut. Wenn du '
        'ihn beim Namen nennst, verliert der Neid seine Schärfe.',
    heute: 'Mach einen winzigen Schritt in Richtung dieses Wunsches. Zehn '
        'Minuten reichen.',
    fragen: [
      DialogFrage('a', 'Wen beneidest du gerade ein bisschen?',
          tipp: 'Es liest niemand mit.'),
      DialogFrage('b', 'Worum genau?', wahl: [
        ReiseWahl('Um etwas, das er oder sie hat', 'hat'),
        ReiseWahl('Um etwas, das er oder sie kann', 'kann'),
        ReiseWahl('Um etwas, das er oder sie sich traut', 'traut'),
      ]),
      DialogFrage(
          'hat',
          'Wenn du es hättest: Was würde sich an einem gewöhnlichen Dienstag '
              'ändern?',
          weiter: 'c'),
      DialogFrage('kann', 'Hast du es je versucht? Was hat dich aufgehalten?',
          weiter: 'c'),
      DialogFrage('traut',
          'Was ist das Schlimmste, das dir passieren könnte? Und das Beste?',
          weiter: 'c'),
      DialogFrage(
          'c',
          'Schreib den Wunsch auf, der darunter liegt. Er beginnt mit „Ich '
              'wünsche mir“.'),
      DialogFrage('d', 'Was hast du schon, das jemand anders gern hätte?',
          ende: true),
    ],
  ),
  Sitzung(
    id: 'maske',
    titel: 'Die Maske am Morgen',
    kurz: 'Wer du für andere bist und wer dahinter wohnt.',
    schatten: true,
    bedeutet: 'Eine Maske ist nichts Schlechtes. Sie schützt. Schwer wird es '
        'nur, wenn du sie auch allein nicht mehr abnehmen kannst.',
    heute: 'Sei heute bei einer Begegnung ein kleines Stück echter als sonst. '
        'Auf „Wie geht’s?“ gibt es mehr Antworten als „Gut“.',
    fragen: [
      DialogFrage('a', 'Wie sollen dich andere sehen? Nenne drei Wörter.'),
      DialogFrage(
          'b', 'Welche drei Wörter sollen sie auf keinen Fall denken?'),
      DialogFrage('c', 'Wo ist die Maske am schwersten?', wahl: [
        ReiseWahl('Bei der Arbeit', 'arbeit'),
        ReiseWahl('Zu Hause', 'heim'),
        ReiseWahl('Im Netz', 'netz'),
      ]),
      DialogFrage('arbeit',
          'Was dürfte dort niemand wissen? Was wäre, wenn es einer wüsste?',
          weiter: 'd'),
      DialogFrage(
          'heim',
          'Wann hast du zu Hause zuletzt gesagt, wie es dir wirklich geht?',
          weiter: 'd'),
      DialogFrage(
          'netz',
          'Was zeigst du dort nicht? Beschreib ein Bild, das du nie '
              'einstellen würdest.',
          weiter: 'd'),
      DialogFrage(
          'd',
          'Lass jetzt sprechen, wer hinter der Maske wohnt. Was sagt er oder '
              'sie?'),
      DialogFrage('e', 'Was antwortest du?', ende: true),
    ],
  ),
  Sitzung(
    id: 'schattengespraech',
    titel: 'Gespräch mit dem Schatten',
    kurz: 'Aktive Imagination nach Jung: Du fragst, eine Gestalt antwortet.',
    schatten: true,
    schwer: true,
    bedeutet: 'Du hast einer Seite zugehört, die sonst im Dunkeln bleibt. '
        'Zuhören heißt nicht folgen. Du entscheidest, was gilt.',
    heute: 'Mach nach diesem Gespräch etwas Handfestes: Geschirr spülen, '
        'Blumen gießen, spazieren gehen.',
    fragen: [
      DialogFrage(
          'a',
          'Denk an eine dunkle Gestalt aus einem Traum oder an eine Seite von '
              'dir, die du nicht magst. Gib ihr ein Aussehen.'),
      DialogFrage('b',
          'Wie weit weg steht sie von dir? Du bestimmst den Abstand.'),
      DialogFrage('c', 'Wie fühlst du dich dabei?', wahl: [
        ReiseWahl('Es geht, ich bin neugierig', 'gut'),
        ReiseWahl('Mir ist unwohl', 'unwohl'),
      ]),
      DialogFrage(
          'unwohl',
          'Dann lass die Gestalt gehen. Schau dich im Raum um und schreib fünf '
              'Dinge auf, die du siehst. Damit ist die Sitzung für heute gut.',
          ende: true),
      DialogFrage(
          'gut', 'Frag sie: Wie heißt du, und seit wann bist du bei mir?'),
      DialogFrage(
          'd',
          'Frag: Wovor willst du mich schützen? Schreib die erste Antwort auf, '
              'auch wenn sie seltsam klingt.'),
      DialogFrage('e', 'Frag: Was brauchst du von mir?'),
      DialogFrage(
          'f',
          'Was kannst du ihr davon geben, ohne dir oder jemandem zu schaden?',
          ende: true),
    ],
  ),
];

/// Beginnings for letters to the younger self.
const briefAnfaenge = [
  'Ich bin es, du, nur viele Jahre später.',
  'Ich habe heute an dich gedacht, weil ',
  'Du kannst es noch nicht wissen, aber ',
  'Es tut mir leid, dass ',
  'Danke, dass du damals ',
];
