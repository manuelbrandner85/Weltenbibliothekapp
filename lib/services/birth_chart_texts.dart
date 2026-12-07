// Plain words for a birth chart and a Human Design chart.

import 'natal_astrology_service.dart';

const _needs = [
  'Bewegung und neue Anfänge',
  'Ruhe, Genuss und Verlässlichkeit',
  'Austausch und Abwechslung',
  'Geborgenheit und vertraute Menschen',
  'Herzlichkeit und Platz für deine Ideen',
  'Klarheit und sinnvolle Aufgaben',
  'Harmonie und ein gutes Miteinander',
  'Tiefe und echtes Vertrauen',
  'Weite und einen Sinn hinter den Dingen',
  'Ziele und Struktur',
  'Freiheit und eigene Ideen',
  'Stille und Mitgefühl',
];

const _looks = [
  'direkt und mutig',
  'ruhig und verlässlich',
  'neugierig und gesprächig',
  'sanft und fürsorglich',
  'warm und selbstbewusst',
  'aufmerksam und genau',
  'freundlich und ausgleichend',
  'eindringlich und ein wenig geheimnisvoll',
  'offen und zuversichtlich',
  'ernsthaft und zielstrebig',
  'eigenwillig und wach',
  'feinfühlig und verträumt',
];

const _signSteps = [
  'Probier heute eine Sache zum ersten Mal aus, auch wenn sie klein ist.',
  'Iss heute eine Mahlzeit ganz in Ruhe, ohne Handy.',
  'Stell heute jemandem eine Frage, die du noch nie gestellt hast.',
  'Melde dich heute bei einem Menschen, der sich nach Zuhause anfühlt.',
  'Zeig heute jemandem etwas, das du selbst gemacht hast.',
  'Bring heute eine kleine Sache in Ordnung, die dich schon länger stört.',
  'Mach heute eine Ecke in deiner Wohnung schöner.',
  'Erzähl heute einem Menschen, dem du vertraust, was dich wirklich beschäftigt.',
  'Lies heute zehn Minuten über ein Thema, von dem du noch nichts weißt.',
  'Schreib dein wichtigstes Ziel für diese Woche auf und mach den ersten Schritt.',
  'Mach heute eine gewohnte Sache bewusst anders als sonst.',
  'Setz dich heute fünf Minuten still hin und schau aus dem Fenster.',
];

/// Signs are 0 (Widder) to 11 (Fische). Leave out what is not certain.
String natalMeaning(int sun, {int? moon, int? ascendant}) => [
      'Mit der Sonne in ${kZodiacSigns[sun]} brauchst du ${_needs[sun]}, '
          'um dich lebendig zu fühlen.',
      if (moon != null)
        'Dein Mond in ${kZodiacSigns[moon]} kommt zur Ruhe durch ${_needs[moon]}.',
      if (ascendant != null)
        'Mit dem Aszendenten ${kZodiacSigns[ascendant]} wirkst du auf andere '
            'zuerst ${_looks[ascendant]}.',
    ].join(' ');

/// What calms the moon, else what feeds the sun.
String natalStep(int sun, {int? moon}) => _signSteps[moon ?? sun];

const natalQuestion = 'Wann hast du dich zuletzt so richtig lebendig gefühlt?';

/// Signs in which [planet] can stand. More than one only without birth time,
/// when [birthUtc] is noon of the birth day.
List<int> possibleSigns(String planet, DateTime birthUtc,
    {required bool timeKnown}) {
  final jd = NatalAstrology.julianDayFromUtc(birthUtc);
  return {
    for (final shift in timeKnown ? const [0.0] : const [-0.5, 0.5])
      (NatalAstrology.longitudesAtJd(jd + shift)[planet]! ~/ 30) % 12,
  }.toList();
}

const _typeTexts = {
  'manifestor':
      'Du bist gut darin, Dinge anzustoßen. Leichter wird es, wenn du anderen vorher kurz Bescheid sagst.',
  'generator':
      'Du hast viel Kraft für Dinge, die dich wirklich ansprechen. Warte, bis etwas auf dich zukommt, und spür dann, ob du Lust darauf hast.',
  'manifesting_generator':
      'Du bist schnell und magst mehrere Dinge zugleich. Spür erst, ob du Lust hast, und sag Bescheid, bevor du loslegst.',
  'projector':
      'Du erkennst gut, was andere brauchen. Dein Rat kommt am besten an, wenn dich jemand danach fragt.',
  'reflector':
      'Du spürst deine Umgebung sehr genau. Lass dir bei großen Entscheidungen etwa einen Monat Zeit.',
};

const _authorityTexts = {
  'emotional': 'Schlaf eine Nacht darüber, bevor du zusagst.',
  'sacral': 'Achte darauf, ob dein Bauch sofort Ja oder Nein sagt.',
  'splenic': 'Achte auf deinen ersten, leisen Eindruck.',
  'ego': 'Frag dich, ob du es wirklich willst und die Kraft dafür hast.',
  'self_projected': 'Sprich darüber, dann hörst du selbst, was stimmt.',
  'lunar': 'Sprich in dieser Zeit mit verschiedenen Menschen darüber.',
  'mental':
      'Besprich es mit Menschen, denen du vertraust, an einem Ort, der dir guttut.',
};

const _typeSteps = {
  'manifestor':
      'Sag heute einer Person kurz Bescheid, bevor du etwas Neues anfängst.',
  'generator':
      'Frag dich heute vor einer Zusage: Habe ich Lust darauf? Antworte erst, wenn du es spürst.',
  'manifesting_generator':
      'Such dir heute die Aufgabe aus, auf die du am meisten Lust hast, und sag jemandem, dass du jetzt damit beginnst.',
  'projector':
      'Warte heute in einem Gespräch ab, bis dich jemand nach deiner Meinung fragt.',
  'reflector':
      'Geh heute an einen Ort, an dem du dich wohlfühlst, und bleib dort zehn Minuten.',
};

String hdMeaning(String type, String authority) =>
    '${_typeTexts[type]} Bei Entscheidungen hilft dir: ${_authorityTexts[authority]}';

String hdStep(String type) => _typeSteps[type]!;

const hdQuestion = 'Welche Entscheidung steht bei dir gerade an?';

const _lines = [
  'Forschen. Du fühlst dich sicher, wenn du einer Sache auf den Grund gegangen bist.',
  'Naturtalent. Manches kannst du einfach. Du brauchst Zeit für dich, bis andere dein Talent sehen und dich rufen.',
  'Ausprobieren. Du lernst, indem du Dinge versuchst. Fehler sind für dich Erfahrung.',
  'Freundschaft. Deine Chancen kommen oft über Menschen, die du schon kennst.',
  'Lösungen. Andere hoffen bei dir oft auf praktische Hilfe. Du darfst auch Nein sagen.',
  'Vorbild. Du schaust gern mit Abstand auf die Dinge und wirst mit den Jahren für andere zum Vorbild.',
];

/// [profile] like "1/3": the conscious and the unconscious line.
String hdProfileText(String profile) {
  final l = profile.split('/').map(int.parse).toList();
  return 'Bewusst, Linie ${l[0]}: ${_lines[l[0] - 1]}\n'
      'Unbewusst, Linie ${l[1]}: ${_lines[l[1] - 1]}';
}
