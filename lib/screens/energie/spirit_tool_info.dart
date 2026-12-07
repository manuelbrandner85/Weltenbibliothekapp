// Texts of the Spirit tools by tile title, and which tools share one tile.

class SpiritToolInfo {
  const SpiritToolInfo({
    required this.subtitle,
    required this.help,
    required this.words,
    this.name,
    this.tab,
    this.leader,
  });

  final String subtitle;

  /// "So geht's".
  final String help;

  /// Everyday words that also find the tool.
  final String words;

  /// Shown instead of the title, which stays the key of the favourites.
  final String? name;

  /// Label inside the shared tile.
  final String? tab;

  /// Title of the tile that this tool belongs to; null for the tile itself.
  final String? leader;
}

/// Title of the tile that contains [title].
String spiritToolLeader(String title) =>
    kSpiritToolInfo[title]?.leader ?? title;

/// All tools behind the tile of [title], the tile itself first.
List<String> spiritToolGroup(String title) {
  final leader = spiritToolLeader(title);
  return [
    leader,
    for (final e in kSpiritToolInfo.entries)
      if (e.value.leader == leader) e.key,
  ];
}

String _plain(String s) => s
    .toLowerCase()
    .replaceAll('ä', 'ae')
    .replaceAll('ö', 'oe')
    .replaceAll('ü', 'ue')
    .replaceAll('ß', 'ss');

/// Tools for [query], best match first. Every word has to occur.
List<String> searchSpiritTools(String query) {
  final words =
      _plain(query).split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
  if (words.isEmpty) return const [];
  final hits = <String, int>{};
  kSpiritToolInfo.forEach((title, info) {
    final name = _plain('$title ${info.name ?? ''}');
    final rest =
        _plain('${info.subtitle} ${info.words}').split(RegExp(r'[^a-z0-9]+'));
    var score = 0;
    for (final w in words) {
      if (name.startsWith(w)) {
        score += 3;
      } else if (name.contains(w)) {
        score += 2;
      } else if (rest.any((r) => r.startsWith(w))) {
        score += 1;
      } else {
        return;
      }
    }
    hits[title] = score;
  });
  final order = kSpiritToolInfo.keys.toList();
  return hits.keys.toList()
    ..sort((a, b) {
      final byScore = hits[b]!.compareTo(hits[a]!);
      return byScore != 0
          ? byScore
          : order.indexOf(a).compareTo(order.indexOf(b));
    });
}

const Map<String, SpiritToolInfo> kSpiritToolInfo = {
  'Mondkalender': SpiritToolInfo(
    subtitle: 'Heute, Monat und Rituale',
    help:
        'Der Kalender zeigt Phase und Zeichen des Mondes für jeden Tag. Tippe auf einen Tag, um Rituale und Hinweise zu lesen.',
    words: 'garten haare schneiden vollmond neumond ritual',
    tab: 'Kalender',
  ),
  'Mondphasen': SpiritToolInfo(
    subtitle: 'Der Mond in den nächsten 7 Tagen',
    help:
        'Oben steht der Mond von heute, darunter die nächsten sieben Tage. Die Phasen werden auf deinem Gerät berechnet.',
    words: 'vollmond neumond schlaf',
    tab: '7 Tage',
    leader: 'Mondkalender',
  ),
  'Erd-Resonanz': SpiritToolInfo(
    subtitle: 'Wie unruhig das Erdmagnetfeld ist',
    help:
        'Die Liste zeigt echte Messwerte der NOAA. Ein hoher Kp-Wert heißt, dass das Magnetfeld der Erde stark schwankt. Darunter steht, was die Stufen bedeuten.',
    words: 'schumann sonnensturm polarlicht unruhe schlaf erde',
  ),
  'Mantras': SpiritToolInfo(
    subtitle: '32 Mantras mit Bedeutung',
    help:
        'Wähle ein Mantra und lies Bedeutung und Aussprache. Sprich es leise oder in Gedanken, so oft es dir guttut.',
    words: 'ruhe liebe schutz sanskrit om',
    tab: 'Sammlung',
  ),
  'Tages-Mantra': SpiritToolInfo(
    subtitle: 'Ein Gedanke für jeden Tag',
    help:
        'Jeden Tag steht hier ein anderes Mantra. Lies es morgens und nimm es mit in den Tag.',
    words: 'spruch zitat',
    tab: 'Heute',
    leader: 'Mantras',
  ),
  'Mantra-Guide': SpiritToolInfo(
    subtitle: 'Schritt für Schritt, 21 Tage lang',
    help:
        'Hier lernst du in einfachen Schritten, was ein Mantra ist und wie du damit übst. Ein Plan begleitet dich 21 Tage.',
    words: 'anfänger einstieg üben',
    name: 'Mantra lernen',
    tab: 'Lernen',
    leader: 'Mantras',
  ),
  'Mantra-Praxis': SpiritToolInfo(
    subtitle: 'Zählkette mit 108 Perlen',
    help:
        'Wähle ein Mantra und starte. Tippe nach jeder Wiederholung, die App zählt bis 108 mit.',
    words: 'mala kette zählen',
    tab: 'Üben',
    leader: 'Mantras',
  ),
  'Biorhythmus': SpiritToolInfo(
    subtitle: 'Deine Wellen über 90 Tage',
    help:
        'Die Wellen beginnen am Tag deiner Geburt. Oben heißt viel Kraft, unten heißt Ruhe. Der Biorhythmus ist eine Überlieferung und wissenschaftlich nicht bestätigt.',
    words: 'körper gefühl geist energie müde',
    tab: '90 Tage',
  ),
  'Bio-Rhythmus': SpiritToolInfo(
    subtitle: 'Körper, Gefühl und Geist heute',
    help:
        'Du siehst auf einen Blick, wo deine drei Wellen heute stehen. Grundlage ist dein Geburtsdatum.',
    words: 'körper müde kraft',
    name: 'Biorhythmus heute',
    tab: 'Heute',
    leader: 'Biorhythmus',
  ),
  'Biorhythmus-Kompat': SpiritToolInfo(
    subtitle: 'Zwei Menschen vergleichen',
    help:
        'Gib das Geburtsdatum einer zweiten Person ein. Du siehst, welche Wellen bei euch gerade ähnlich verlaufen.',
    words: 'partner liebe beziehung freund',
    name: 'Biorhythmus zu zweit',
    tab: 'Zu zweit',
    leader: 'Biorhythmus',
  ),
  'Numerologie': SpiritToolInfo(
    subtitle: 'Die Zahlen deines Lebens',
    help:
        'Aus Name und Geburtsdatum werden deine Zahlen berechnet. Dazu liest du Bedeutung und Rechenweg.',
    words: 'lebenszahl schicksal name geburtstag',
    tab: 'Meine Zahlen',
  ),
  'Alltags-Numerologie': SpiritToolInfo(
    subtitle: 'Hausnummer, Telefon, Kennzeichen',
    help:
        'Gib eine Adresse, Telefonnummer oder ein Kennzeichen ein. Die Zahl dahinter wird für dich berechnet.',
    words: 'adresse haus wohnung auto telefon',
    tab: 'Alltag',
    leader: 'Numerologie',
  ),
  'Beziehungs-Numerologie': SpiritToolInfo(
    subtitle: 'Zwei Lebenszahlen vergleichen',
    help:
        'Gib das Geburtsdatum der zweiten Person ein. Du siehst, wie die beiden Lebenszahlen zusammen gedeutet werden.',
    words: 'liebe partner paar beziehung',
    tab: 'Zu zweit',
    leader: 'Numerologie',
  ),
  'Numerologie-Quiz': SpiritToolInfo(
    subtitle: '30 Fragen in 3 Stufen',
    help:
        'Beantworte die Fragen und prüfe, wie viel du schon über Zahlen weißt.',
    words: 'lernen test spiel',
    tab: 'Quiz',
    leader: 'Numerologie',
  ),
  'Archetypen': SpiritToolInfo(
    subtitle: 'Deine inneren Muster',
    help:
        'Archetypen sind Urbilder wie Held oder Weiser. Lies, welche Muster zu dir passen könnten und was sie dir zeigen.',
    words: 'jung persönlichkeit charakter',
    tab: 'Übersicht',
  ),
  'Archetypen-Quiz': SpiritToolInfo(
    subtitle: '12 Fragen zu deinem Muster',
    help:
        'Wähle bei jeder Frage, was am ehesten zu dir passt. Am Ende siehst du dein stärkstes Muster.',
    words: 'test persönlichkeit jung',
    tab: 'Quiz',
    leader: 'Archetypen',
  ),
  'Chakren': SpiritToolInfo(
    subtitle: 'Die 7 Energiezentren',
    help:
        'Tippe auf ein Chakra, um mehr darüber zu lesen. Chakren stammen aus der indischen Tradition und sind keine medizinische Aussage.',
    words: 'energie herz körper blockade',
  ),
  'Kabbala': SpiritToolInfo(
    subtitle: 'Lebensbaum mit 22 Pfaden',
    help:
        'Der Lebensbaum hat zehn Sphären und 22 Pfade. Hier liest du, was sie für dich bedeuten können.',
    words: 'baum juden mystik',
  ),
  'Hermetik': SpiritToolInfo(
    subtitle: 'Die sieben hermetischen Gesetze',
    help:
        'Lies die sieben Gesetze und wie sie zu deinem Profil gedeutet werden.',
    words: 'kybalion prinzipien weisheit',
    tab: 'Gesetze',
  ),
  'Reality-Check': SpiritToolInfo(
    subtitle: 'Die Gesetze auf deine Lage anwenden',
    help:
        'Beschreibe kurz deine Situation. Danach gehst du sie mit den sieben Gesetzen durch.',
    words: 'problem entscheidung situation hilfe',
    name: 'Meine Frage',
    tab: 'Meine Frage',
    leader: 'Hermetik',
  ),
  'Gematria': SpiritToolInfo(
    subtitle: 'Wörter als Zahlen',
    help:
        'Gib ein Wort oder einen Namen ein. Jeder Buchstabe hat einen Zahlenwert, die Summe wird dir angezeigt.',
    words: 'buchstaben name wort hebräisch',
  ),
  'Lernreihen': SpiritToolInfo(
    subtitle: '17 Lernwege, jeden Tag ein Stück',
    help: 'Wähle eine Reihe und lies jeden Tag einen kurzen Abschnitt.',
    words: 'kurs lernen wissen',
  ),
  'Spirit-Profil': SpiritToolInfo(
    subtitle: '10 Auswertungen in einem Bericht',
    help:
        'Dein Bericht fasst zehn Auswertungen aus deinem Profil zusammen. Fehlt etwas, ergänze dein Geburtsdatum im Profil.',
    words: 'bericht überblick persönlichkeit',
  ),
  'Tarot': SpiritToolInfo(
    subtitle: 'Deine Karte für heute',
    help:
        'Stell dir eine Frage und zieh deine Karte. Sie gilt bis Mitternacht.',
    words: 'karten zukunft frage heute liebe',
    tab: 'Tageskarte',
  ),
  'Tarot-Orakel': SpiritToolInfo(
    subtitle: 'Karten legen und deuten lassen',
    help:
        'Stell eine Frage, wähle eine Legung und zieh die Karten. Danach kannst du sie dir deuten lassen.',
    words: 'karten zukunft frage liebe',
    name: 'Tarot legen',
    tab: 'Legen',
    leader: 'Tarot',
  ),
  'Tarot-Lexikon': SpiritToolInfo(
    subtitle: 'Alle 78 Karten erklärt',
    help: 'Suche eine Karte und lies ihre Bedeutung.',
    words: 'karten bedeutung nachschlagen',
    tab: 'Lexikon',
    leader: 'Tarot',
  ),
  'Pendel': SpiritToolInfo(
    subtitle: 'Ja oder Nein fragen',
    help:
        'Stell eine Frage, die man mit Ja oder Nein beantworten kann, und starte das Pendel. Die Antwort ist Zufall und soll dir beim Nachdenken helfen.',
    words: 'frage entscheidung antwort',
  ),
  'Kristalle': SpiritToolInfo(
    subtitle: '70 Steine und ihre Bedeutung',
    help:
        'Suche einen Stein und lies, wofür er in der Tradition steht. Steine ersetzen keinen Arzt.',
    words: 'stein edelstein heilstein schutz liebe',
    tab: 'Sammlung',
  ),
  'Kristall-Finder': SpiritToolInfo(
    subtitle: '3 Fragen, 3 passende Steine',
    help:
        'Beantworte drei Fragen. Danach siehst du drei Steine, die dazu passen.',
    words: 'stein edelstein welcher',
    tab: 'Finden',
    leader: 'Kristalle',
  ),
  'Kristall-Kombi': SpiritToolInfo(
    subtitle: 'Passen zwei Steine zusammen?',
    help:
        'Wähle zwei Steine. Du liest, wie sie nach der Tradition zusammen wirken.',
    words: 'stein edelstein zusammen',
    name: 'Steine kombinieren',
    tab: 'Kombinieren',
    leader: 'Kristalle',
  ),
  'Geburtsstein-Matcher': SpiritToolInfo(
    subtitle: 'Steine zu deinem Geburtstag',
    help: 'Aus Monat, Sternzeichen und Lebenszahl ergeben sich deine Steine.',
    words: 'stein edelstein geburtstag sternzeichen',
    name: 'Geburtsstein',
    tab: 'Geburtsstein',
    leader: 'Kristalle',
  ),
  'Meine Kristalle': SpiritToolInfo(
    subtitle: 'Deine eigene Sammlung',
    help:
        'Trage die Steine ein, die du besitzt. So hast du deine Sammlung immer dabei.',
    words: 'stein edelstein besitz',
    tab: 'Meine',
    leader: 'Kristalle',
  ),
  'Kristall-Foto-KI': SpiritToolInfo(
    subtitle: 'Stein per Foto erkennen',
    help:
        'Fotografiere einen Stein bei Tageslicht. Die KI nennt, welcher es sein könnte. Das ist eine Schätzung und braucht Internet.',
    words: 'stein edelstein kamera bild',
    name: 'Kristall per Foto',
    tab: 'Foto',
    leader: 'Kristalle',
  ),
  'Meditation': SpiritToolInfo(
    subtitle: 'Stille mit Gong',
    help: 'Stell die Dauer ein und starte. Ein Gong beendet die Zeit.',
    words: 'ruhe stress entspannen schlaf timer',
    tab: 'Stille',
  ),
  'Audio-Meditation': SpiritToolInfo(
    subtitle: 'Meditationen zum Zuhören',
    help: 'Wähle eine Meditation, mach es dir bequem und hör zu.',
    words: 'ruhe stress entspannen schlaf stimme angst',
    tab: 'Geführt',
    leader: 'Meditation',
  ),
  'Aura-Quiz': SpiritToolInfo(
    subtitle: '12 Fragen zu deiner Aura-Farbe',
    help:
        'Beantworte zwölf Fragen nach Gefühl. Das Ergebnis ist eine Deutung deiner Antworten, keine Messung.',
    words: 'farbe test ausstrahlung',
  ),
  'Epigenetik': SpiritToolInfo(
    subtitle: '12 gesunde Gewohnheiten',
    help:
        'Lies, was über Schlaf, Essen und Bewegung bekannt ist, und such dir eine Gewohnheit aus. Das ersetzt keinen Arzt.',
    words: 'gene gesundheit ernährung schlaf',
  ),
  'Frequenzen': SpiritToolInfo(
    subtitle: 'Töne zum Entspannen',
    help:
        'Wähle einen Ton und stell die Lautstärke leise ein. Für binaurale Töne brauchst du Kopfhörer.',
    words: 'musik solfeggio 432 528 schlaf ruhe klang',
  ),
  'Akasha-Chronik': SpiritToolInfo(
    subtitle: 'Tagebuch mit Stimmung',
    help:
        'Schreib auf, was dich bewegt, und wähle deine Stimmung. Auf Wunsch gibt dir die KI einen Gedanken dazu.',
    words: 'schreiben notizen gefühl stimmung',
  ),
  'Heilige Geometrie': SpiritToolInfo(
    subtitle: 'Formen selbst aufbauen',
    help: 'Baue die Formen Schritt für Schritt auf.',
    words: 'blume des lebens muster kreis',
    tab: 'Zeichnen',
  ),
  'Animierte Geometrie': SpiritToolInfo(
    subtitle: '8 Formen entstehen vor dir',
    help: 'Wähle eine Form und sieh zu, wie sie Linie für Linie entsteht.',
    words: 'blume des lebens muster metatron',
    tab: 'Ansehen',
    leader: 'Heilige Geometrie',
  ),
  'Erdung': SpiritToolInfo(
    subtitle: '10 Übungen zum Ankommen',
    help: 'Such dir eine Übung aus und folge den Schritten.',
    words: 'ruhe stress angst natur boden',
  ),
  'Transformation': SpiritToolInfo(
    subtitle: 'Deine Entwicklung sehen',
    help:
        'Bewerte regelmäßig fünf Lebensbereiche. Die Kurve zeigt, was sich verändert.',
    words: 'ziele veränderung wachstum kurve',
  ),
  'Vor/Nach-Foto': SpiritToolInfo(
    subtitle: 'Veränderung in Bildern',
    help:
        'Nimm ab und zu ein Foto auf. Später stellst du zwei Bilder nebeneinander.',
    words: 'bild kamera vergleich',
    name: 'Vorher und nachher',
  ),
  'Heilige Symbole': SpiritToolInfo(
    subtitle: 'Zeichen aus vielen Kulturen',
    help: 'Tippe auf ein Symbol und lies Herkunft und Bedeutung.',
    words: 'zeichen schutz kultur',
  ),
  'Yoga Asanas': SpiritToolInfo(
    subtitle: '40 Übungen mit Anleitung',
    help:
        'Wähle eine Haltung und folge der Anleitung. Hör auf, wenn etwas weh tut.',
    words: 'körper dehnen sport rücken',
    name: 'Yoga',
  ),
  'Götter-Orakel': SpiritToolInfo(
    subtitle: '30 Gottheiten',
    help: 'Zieh eine Gottheit und lies ihre Botschaft für dich.',
    words: 'göttin gott mythologie karte',
    tab: 'Botschaft',
  ),
  'Götter-Dialog': SpiritToolInfo(
    subtitle: 'Mit einer Gottheit schreiben',
    help:
        'Wähle eine Gottheit und schreib ihr. Die Antworten kommen von einer KI und brauchen Internet.',
    words: 'chat ki gott mythologie',
    tab: 'Gespräch',
    leader: 'Götter-Orakel',
  ),
  'Traumdeutung': SpiritToolInfo(
    subtitle: 'Träume festhalten und deuten',
    help:
        'Schreib deinen Traum auf. Danach siehst du, wofür seine Bilder stehen können.',
    words: 'traum schlaf nacht albtraum',
    tab: 'Deuten',
  ),
  'Traum-Muster KI': SpiritToolInfo(
    subtitle: 'Was in deinen Träumen wiederkehrt',
    help:
        'Die KI sucht nach Bildern, die in deinen Träumen öfter vorkommen. Dafür brauchst du einige gespeicherte Träume und Internet.',
    words: 'traum schlaf jung',
    name: 'Traum-Muster',
    tab: 'Muster',
    leader: 'Traumdeutung',
  ),
  'Körperscan': SpiritToolInfo(
    subtitle: 'Beschwerden und Chakren',
    help:
        'Wähle, was du spürst. Du liest, welches Chakra die Tradition damit verbindet. Bei Beschwerden geh bitte zum Arzt.',
    words: 'schmerz körper symptom kopfweh',
    tab: 'Fragen',
  ),
  'Audio-Körperscan': SpiritToolInfo(
    subtitle: '10 Minuten durch den Körper',
    help: 'Leg dich hin und folge der Stimme durch deinen Körper.',
    words: 'entspannen schlaf stress stimme',
    tab: 'Anhören',
    leader: 'Körperscan',
  ),
  'Ahnenarbeit': SpiritToolInfo(
    subtitle: 'Ahnen, Muster und Rituale',
    help:
        'Trage deine Ahnen ein und halte fest, was sich in der Familie wiederholt. Dazu findest du Rituale.',
    words: 'familie eltern großeltern',
    tab: 'Ahnen',
  ),
  'Stammbaum': SpiritToolInfo(
    subtitle: 'Deine Familie über 3 Generationen',
    help:
        'Tippe auf ein Feld und trage einen Namen ein. Alles bleibt auf deinem Gerät.',
    words: 'familie eltern großeltern',
    tab: 'Stammbaum',
    leader: 'Ahnenarbeit',
  ),
  'Schamanen-Reise': SpiritToolInfo(
    subtitle: 'Geführte Reise in 3 Welten',
    help:
        'Wähle eine Welt. Setz dich sicher hin, schließ die Augen und hör zu. Nicht beim Autofahren.',
    words: 'trommel trance krafttier',
    tab: 'Reise',
  ),
  'Trommel-Timer': SpiritToolInfo(
    subtitle: 'Trommeln und aufschreiben',
    help:
        'Wähle ein Tempo und eine Dauer. Danach kannst du aufschreiben, was du erlebt hast.',
    words: 'trommeln rhythmus trance',
    tab: 'Trommel',
    leader: 'Schamanen-Reise',
  ),
  'Geburtshoroskop 360°': SpiritToolInfo(
    subtitle: 'Dein Himmel bei der Geburt',
    help:
        'Das Rad zeigt, wo Sonne, Mond und Planeten bei deiner Geburt standen. Für den Aszendenten brauchst du Geburtszeit und Ort.',
    words: 'sternzeichen aszendent astrologie planeten',
    name: 'Geburtshoroskop',
    tab: 'Horoskop',
  ),
  'Horoskop-Lexikon': SpiritToolInfo(
    subtitle: 'Planeten und Zeichen erklärt',
    help:
        'Hier berechnest du ein Horoskop und liest nach, was Planeten und Zeichen bedeuten.',
    words: 'sternzeichen astrologie nachschlagen',
    tab: 'Lexikon',
    leader: 'Geburtshoroskop 360°',
  ),
  'Synastrie-Chart': SpiritToolInfo(
    subtitle: 'Zwei Horoskope vergleichen',
    help:
        'Gib die Geburtsdaten der zweiten Person ein. Du siehst, wie eure Planeten zueinander stehen.',
    words: 'liebe partner paar beziehung',
    name: 'Horoskop zu zweit',
    tab: 'Zu zweit',
    leader: 'Geburtshoroskop 360°',
  ),
  'Human Design': SpiritToolInfo(
    subtitle: 'Typ, Strategie und 9 Zentren',
    help:
        'Die Karte zeigt deinen Typ und deine Zentren. Sie braucht Geburtsdatum und eine möglichst genaue Geburtszeit.',
    words: 'typ projektor generator manifestor',
    tab: 'Meine Karte',
  ),
  'HD-Lexikon': SpiritToolInfo(
    subtitle: 'Tore, Profile und Kanäle',
    help: 'Hier liest du nach, was Tore, Profile und Kanäle bedeuten.',
    words: 'human design nachschlagen',
    name: 'Human-Design-Lexikon',
    tab: 'Lexikon',
    leader: 'Human Design',
  ),
  'Runen-Orakel': SpiritToolInfo(
    subtitle: '24 alte Runen befragen',
    help:
        'Stell eine Frage und zieh deine Runen. Danach liest du ihre Bedeutung.',
    words: 'wikinger germanen frage zukunft',
    tab: 'Ziehen',
  ),
  'Galdr-Meditation': SpiritToolInfo(
    subtitle: 'Runen als Gesang',
    help:
        'Wähle eine Rune und eine Dauer. Atme ein und sing den Laut beim Ausatmen.',
    words: 'wikinger gesang atem',
    tab: 'Singen',
    leader: 'Runen-Orakel',
  ),
  'Bind-Rune': SpiritToolInfo(
    subtitle: '2 bis 3 Runen zu einem Zeichen',
    help:
        'Wähle zwei oder drei Runen. Daraus entsteht ein gemeinsames Zeichen für deinen Wunsch.',
    words: 'wikinger schutz talisman',
    name: 'Binderune',
    tab: 'Verbinden',
    leader: 'Runen-Orakel',
  ),
  'Affirmationen': SpiritToolInfo(
    subtitle: 'Gute Sätze für jeden Tag',
    help: 'Wähle ein Thema und lies oder hör die Sätze.',
    words: 'selbstliebe mut angst erfolg positiv',
    tab: 'Sätze',
  ),
  'Voice-Affirmation': SpiritToolInfo(
    subtitle: 'Mit deiner eigenen Stimme',
    help: 'Sprich deinen Satz ein und hör ihn dir jeden Tag an.',
    words: 'stimme aufnahme selbstliebe',
    name: 'Eigene Stimme',
    tab: 'Aufnehmen',
    leader: 'Affirmationen',
  ),
  'Biometrie-Analyse': SpiritToolInfo(
    subtitle: 'Puls und Erholung als Kurve',
    help:
        'Die Kurven zeigen gemessene Werte deiner Sitzungen. Sie ersetzen keine Untersuchung.',
    words: 'herz puls gesundheit messen',
  ),
  'I-Ging Münzwurf': SpiritToolInfo(
    subtitle: '3 Münzen, 64 Zeichen',
    help:
        'Stell eine Frage und wirf die Münzen. Aus sechs Würfen entsteht ein Zeichen mit einer Deutung.',
    words: 'china orakel frage wandlung',
  ),
  'Planeten & Transite': SpiritToolInfo(
    subtitle: 'Wo die Planeten heute stehen',
    help:
        'Du siehst die Stellung der Planeten von heute und was sie nach der Astrologie bedeutet.',
    words: 'astrologie merkur rückläufig',
  ),
  'Spirituelle Recherche': SpiritToolInfo(
    subtitle: 'Bücher, Studien und Wissen',
    help:
        'Gib ein Thema ein. Die Suche zeigt Bücher, Studien und Artikel und braucht Internet.',
    words: 'buch studie suche lesen',
  ),
};
