// A question and a small task from each deity, for the card of the day and
// for the chat when there is no connection.

/// Name used everywhere. Cards saved by older versions have another spelling.
String deityName(String name) =>
    const {'Athena': 'Athene', 'Freyja': 'Freya'}[name] ?? name;

const goddesses = {
  'Aphrodite', 'Athene', 'Isis', 'Kali', 'Quan Yin', 'Freya', 'Hera', //
  'Demeter', 'Artemis', 'Hekate', 'Persephone', 'Bastet', 'Maat', 'Frigg',
  'Lakshmi', 'Sarasvati', 'Brigid', 'Inanna', 'Tiamat', //
};

/// Question, then task.
const deityQuestions = {
  'Aphrodite': [
    'Was magst du an dir, ohne Wenn und Aber?',
    'Mach dir selbst ein Kompliment und sag es laut.',
  ],
  'Athene': [
    'Welche Antwort kennst du schon, obwohl du noch andere fragst?',
    'Schreib zu einer offenen Frage je zwei Gründe dafür und dagegen auf.',
  ],
  'Isis': [
    'Wem tut deine Nähe gut, und wer sorgt für dich?',
    'Koch dir oder jemandem etwas Warmes.',
  ],
  'Kali': [
    'Was trägst du mit dir herum, das du nicht mehr brauchst?',
    'Wirf einen Gegenstand weg, der dich an etwas Vergangenes bindet.',
  ],
  'Quan Yin': [
    'Wo bist du strenger zu dir als zu anderen?',
    'Sprich heute einmal so mit dir wie mit einem Kind, das du magst.',
  ],
  'Freya': [
    'Wofür lohnt es sich, dass du dich einsetzt?',
    'Setz dich heute für eine Sache ein, die dir am Herzen liegt.',
  ],
  'Zeus': [
    'Wofür trägst du Verantwortung, und wofür nicht?',
    'Triff eine Entscheidung, auf die andere warten.',
  ],
  'Hera': [
    'Wo gibst du mehr, als du bekommst?',
    'Sag einem nahen Menschen, was du dir von ihm wünschst.',
  ],
  'Poseidon': [
    'Welches Gefühl kommt heute wie eine Welle?',
    'Trink ein Glas Wasser ganz langsam und atme dabei ruhig.',
  ],
  'Demeter': [
    'Was wächst bei dir, weil du geduldig warst?',
    'Gieß eine Pflanze oder sä etwas aus.',
  ],
  'Apollon': [
    'Was brauchst du, um klarer zu sehen?',
    'Hör ein Lied ganz bewusst, ohne etwas nebenbei zu tun.',
  ],
  'Artemis': [
    'Welchen Freiraum möchtest du besser schützen?',
    'Geh zwanzig Minuten allein nach draußen.',
  ],
  'Ares': [
    'Wofür willst du deine Kraft wirklich einsetzen?',
    'Beweg dich, bis du ins Schwitzen kommst, so wie es dir guttut.',
  ],
  'Hephaistos': [
    'Was könntest du mit dem schaffen, was schon da ist?',
    'Reparier eine Kleinigkeit, die schon lange kaputt ist.',
  ],
  'Hermes': [
    'Welche Nachricht schiebst du vor dir her?',
    'Schick die Nachricht ab oder ruf an.',
  ],
  'Dionysos': [
    'Wann hast du zuletzt etwas nur aus Freude getan?',
    'Tanz zu einem Lied, auch wenn niemand zusieht.',
  ],
  'Hekate': [
    'Zwischen welchen Wegen stehst du gerade?',
    'Schreib beide Wege auf und warte mit der Wahl bis morgen.',
  ],
  'Persephone': [
    'Was hat dir durch eine dunkle Zeit geholfen?',
    'Hol dir ein Stück Natur ins Zimmer, einen Zweig oder eine Blume.',
  ],
  'Osiris': [
    'Was ist zu Ende gegangen, und was konnte dadurch beginnen?',
    'Zünde eine Kerze an und denk an etwas, das vorbei sein darf.',
  ],
  'Bastet': [
    'Was macht dein Zuhause zu einem guten Ort?',
    'Spiel heute zehn Minuten, mit einem Menschen, einem Tier oder allein.',
  ],
  'Thoth': [
    'Was geht dir seit Tagen durch den Kopf?',
    'Schreib fünf Minuten lang alles auf, ohne abzusetzen.',
  ],
  'Maat': [
    'Was würde dein Herz heute leichter machen?',
    'Bring eine kleine Unehrlichkeit in Ordnung.',
  ],
  'Odin': [
    'Was willst du verstehen, und was gibst du dafür?',
    'Lies heute zehn Minuten zu einer Frage, die dich beschäftigt.',
  ],
  'Thor': [
    'Wen oder was möchtest du beschützen?',
    'Hilf heute jemandem bei etwas Schwerem.',
  ],
  'Frigg': [
    'Was ahnst du schon länger?',
    'Plan etwas Schönes für deine Familie oder deine Freunde.',
  ],
  'Lakshmi': [
    'Wovon hast du genug?',
    'Schreib drei Dinge auf, für die du heute dankbar bist.',
  ],
  'Sarasvati': [
    'Was möchtest du gern noch lernen?',
    'Sing ein Lied oder lern fünf neue Wörter.',
  ],
  'Ganesha': [
    'Welches Hindernis hat dir schon einmal einen besseren Weg gezeigt?',
    'Räum eine Kleinigkeit aus dem Weg, die dich täglich stört.',
  ],
  'Shiva': [
    'Was hörst du, wenn es ganz still ist?',
    'Sitz fünf Minuten still und zähl nur deine Atemzüge.',
  ],
  'Brigid': [
    'Was hält dein inneres Feuer am Brennen?',
    'Mach heute zehn Minuten etwas mit deinen Händen.',
  ],
  'Quetzalcóatl': [
    'Was verbindet deine Träume mit deinem Alltag?',
    'Schau heute eine Minute in den Himmel und spür dabei deine Füße am Boden.',
  ],
  'Inanna': [
    'Was musst du ablegen, um weiterzukommen?',
    'Räum ein Fach aus und behalte nur, was du wirklich brauchst.',
  ],
  'Schamasch': [
    'Wo bist du gerade nicht ganz ehrlich?',
    'Sag heute eine Sache freundlich so, wie sie ist.',
  ],
  'Marduk': [
    'Welches Durcheinander braucht heute deine Hand?',
    'Teile eine große Aufgabe in drei kleine und beginne mit der ersten.',
  ],
  'Tiamat': [
    'Welche Wut möchte, dass du ihr zuhörst?',
    'Schreib auf, was dich ärgert, und lies es danach ruhig durch.',
  ],
  'Anubis': [
    'Wovon hast du dich noch nicht richtig verabschiedet?',
    'Zünde eine Kerze für jemanden an, der dir fehlt.',
  ],
  'Horus': [
    'Wie sieht deine Frage von weit oben aus?',
    'Geh heute an einen Ort, von dem du weit schauen kannst.',
  ],
  'Loki': [
    'Welche Regel befolgst du nur aus Gewohnheit?',
    'Mach heute eine Sache ganz anders als sonst.',
  ],
  'Vishnu': [
    'Was in deinem Leben verdient deinen Schutz?',
    'Pflege heute etwas, das dir schon lange gehört.',
  ],
  'Krishna': [
    'Was würdest du tun, auch wenn niemand dich dafür lobt?',
    'Mach heute Musik an und tanze ein Lied lang.',
  ],
  'Mithras': [
    'Wem hast du etwas versprochen, das noch offen ist?',
    'Löse heute ein kleines Versprechen ein.',
  ],
  'Tezcatlipoca': [
    'Was siehst du an dir nicht gern?',
    'Schau eine Minute in den Spiegel und sag dir etwas Wahres und Gutes.',
  ],
};
