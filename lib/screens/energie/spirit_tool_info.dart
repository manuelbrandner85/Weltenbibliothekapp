// Texts of the Spirit tools by tile title, and which tools share one tile.

import '../../data/crystal_library.dart';

class SpiritToolInfo {
  const SpiritToolInfo({
    required String subtitle,
    required this.help,
    required this.words,
    this.name,
    this.tab,
    this.leader,
  }) : _subtitle = subtitle;

  final String _subtitle;

  /// Counts come from the data, so they cannot grow old.
  String get subtitle =>
      _subtitle.replaceFirst('{steine}', '${crystalLibrary.length}');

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

/// Tools that now live in another one, for saved favourites.
const kMovedSpiritTools = {
  'Bio-Rhythmus': 'Biorhythmus',
  'Biorhythmus-Kompat': 'Ihr zwei',
  'Beziehungs-Numerologie': 'Ihr zwei',
  'Synastrie-Chart': 'Ihr zwei',
  'Horoskop-Lexikon': 'Geburtshoroskop 360°',
  'HD-Lexikon': 'Human Design',
  'Biometrie-Analyse': 'Spirit-Profil',
  'Stammbaum': 'Ahnenarbeit',
};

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
  'Guter Tag': SpiritToolInfo(
    subtitle: 'Wann dein Vorhaben gut passt',
    help:
        'Wähle, was du vorhast. Du siehst drei Tage aus den nächsten 30, die nach Mondphase, Mondzeichen und Wochentag gut passen. Dringendes verschiebst du nie deswegen.',
    words:
        'vorhaben termin vertrag reise gespräch prüfung umzug treffen wann zeitpunkt',
    tab: 'Guter Tag',
    leader: 'Mondkalender',
  ),
  'Neumond-Wünsche': SpiritToolInfo(
    subtitle: 'Aufschreiben und am Vollmond nachschauen',
    help:
        'Schreib auf, was du dir wünschst. Am nächsten Vollmond schaust du nach, was daraus geworden ist. Wenn du willst, erinnert dich dein Handy. Alles bleibt auf deinem Handy.',
    words: 'wunsch wünschen vollmond ritual ziel manifestieren erinnerung',
    tab: 'Wünsche',
    leader: 'Mondkalender',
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
    subtitle: 'Heute und die nächsten 90 Tage',
    help:
        'Die Wellen beginnen am Tag deiner Geburt. Oben heißt viel Kraft, unten heißt Ruhe. Der Biorhythmus ist eine Überlieferung und wissenschaftlich nicht bestätigt.',
    words: 'körper gefühl geist energie müde kraft',
  ),
  'Ihr zwei': SpiritToolInfo(
    subtitle: 'Was euch verbindet und was diese Woche passt',
    help:
        'Wähle einen Menschen aus deiner Liste oder trage ihn ein. Du liest, was leicht läuft, worüber ihr reden könnt und was diese Woche passt. Unter „Mehr dazu“ findest du Horoskop, Zahlen und Biorhythmus zu zweit.',
    words:
        'liebe partner paar beziehung freund synastrie horoskop numerologie biorhythmus zu zweit',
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
  'Numerologie-Quiz': SpiritToolInfo(
    subtitle: '30 Fragen in 3 Stufen',
    help:
        'Beantworte die Fragen und prüfe, wie viel du schon über Zahlen weißt.',
    words: 'lernen test spiel',
    tab: 'Quiz',
    leader: 'Numerologie',
  ),
  'Lo-Shu-Quadrat': SpiritToolInfo(
    subtitle: 'Dein Geburtstag in neun Feldern',
    help:
        'Die Ziffern deines Geburtstags wandern in ein altes Zahlenquadrat. Helle Felder sind deine Stärken, dunkle darfst du üben.',
    words: 'china magisches quadrat zahlen geburtstag stärken loshu',
    tab: 'Lo-Shu',
    leader: 'Numerologie',
  ),
  'Namen vergleichen': SpiritToolInfo(
    subtitle: 'Bis zu vier Namen nebeneinander',
    help:
        'Schreib zwei bis vier Namen auf, zum Beispiel deinen Geburtsnamen und deinen neuen Namen. Du liest, wie jeder nach der Zahlenlehre klingt.',
    words: 'vorname nachname ehename künstlername babyname taufe hochzeit',
    tab: 'Namen',
    leader: 'Numerologie',
  ),
  'Enneagramm': SpiritToolInfo(
    subtitle: '36 Fragen zu neun Typen',
    help:
        'Antworte, wie du wirklich bist, und nicht, wie du gern wärst. Danach siehst du, welcher der neun Typen dir am nächsten kommt.',
    words: 'persönlichkeit typ test charakter flügel',
  ),
  'Ikigai': SpiritToolInfo(
    subtitle: 'Vier Fragen nach deinem Sinn',
    help:
        'Schreib zu jeder Frage auf, was dir einfällt. Deine Antworten stehen danach in deinem Tagebuch.',
    words: 'sinn beruf japan lebensziel freude',
  ),
  'Handlinien': SpiritToolInfo(
    subtitle: 'Vier Linien deiner Hand',
    help:
        'Such die vier Linien in deiner Hand und tippe an, wie sie bei dir aussehen.',
    words: 'handlesen chiromantie hand lebenslinie herzlinie palmistry',
  ),
  'Krafttiere': SpiritToolInfo(
    subtitle: 'Tiere und ihre Bedeutung',
    help: 'Such ein Tier und lies, was verschiedene Völker über es erzählen.',
    words: 'tier totem schamane wolf adler bär',
  ),
  'Astralreisen': SpiritToolInfo(
    subtitle: 'Tagebuch für Reisen im Schlaf',
    help:
        'Schreib auf, was du außerhalb deines Körpers erlebt hast. Du findest hier auch Wege, die andere beschreiben.',
    words: 'außerkörperlich obe astral klartraum luzid seele schlaf',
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
    subtitle: 'Deine Sephira im Lebensbaum',
    help:
        'Zuerst siehst du die Sephira, die zu deinem Geburtsdatum gehört. Der Lebensbaum hat zehn Sphären und 22 Pfade. Hier liest du, was sie für dich bedeuten können.',
    words: 'baum juden mystik',
  ),
  'Hermetik': SpiritToolInfo(
    subtitle: 'Jeden Tag ein Gesetz als kleine Aufgabe',
    help:
        'Unter „Heute“ steht das Gesetz des Tages mit einer Aufgabe zum Abhaken. In den anderen Reitern liest du alle sieben Gesetze.',
    words: 'kybalion prinzipien weisheit',
    tab: 'Gesetze',
  ),
  'Reality-Check': SpiritToolInfo(
    subtitle: 'Die Gesetze auf deine Lage anwenden',
    help:
        'Beschreibe kurz deine Situation. Die App sucht das passende Gesetz heraus und zeigt, was du damit tun kannst.',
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
    name: 'Dein Überblick',
    subtitle: 'Zahlen, Sterne und Übung auf einer Seite',
    help:
        'Hier steht zusammen, was die Werkzeuge über dich wissen, dazu ein Schritt für diese Woche. Fehlt etwas, führt dich ein Knopf dorthin.',
    words: 'bericht profil persönlichkeit',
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
  'Tarot-Geburtskarte': SpiritToolInfo(
    subtitle: 'Die Karten zu deinem Geburtstag',
    help:
        'Wir zählen Tag, Monat und Jahr deiner Geburt zusammen. Die Summe führt zu einer, zwei oder drei großen Tarotkarten. Unten siehst du den Rechenweg.',
    words: 'geburtstag seelenkarte persönlichkeitskarte quersumme arkana',
    tab: 'Geburtskarte',
    leader: 'Tarot',
  ),
  'Buchorakel': SpiritToolInfo(
    subtitle: 'Eine zufällige Stelle aus alten Büchern',
    help:
        'Denk an eine Frage und schlag ein Buch auf. Der Zufall sucht eine echte Stelle aus. Du kannst sie im Buch weiterlesen oder in dein Tagebuch schreiben.',
    words:
        'frage antwort bibliomantie zitat spruch buch edda buddha nietzsche märchen',
  ),
  'Pendel': SpiritToolInfo(
    subtitle: 'Ja oder Nein fragen',
    help:
        'Stell eine Frage, die man mit Ja oder Nein beantworten kann, und starte das Pendel. Die Antwort ist Zufall und soll dir beim Nachdenken helfen.',
    words: 'frage entscheidung antwort',
  ),
  'Kristalle': SpiritToolInfo(
    subtitle: '{steine} Steine und ihre Bedeutung',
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
    subtitle: 'Welcher Stein passt zu deinem?',
    help:
        'Wähle dein Ziel und einen Stein. Du bekommst einen passenden Partner und liest, wie man beide nach der Tradition benutzt.',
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
        'Trage die Steine ein, die du besitzt. Unter „Was brauchst du heute?“ wählt die App einen davon für dich aus.',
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
    tab: 'Auswahl',
  ),
  'Frequenz-Generator': SpiritToolInfo(
    subtitle: 'Töne von 1 bis 40 Hz selbst einstellen',
    help:
        'Schieb den Regler auf das Tempo, das du hören willst, oder wähle eine Stufe. Für die Schwebung brauchst du Kopfhörer.',
    words: 'delta theta alpha beta gamma schumann binaural ton klang',
    tab: 'Selbst einstellen',
    leader: 'Frequenzen',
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
  'Merkaba': SpiritToolInfo(
    subtitle: 'Den Stern von allen Seiten ansehen',
    help:
        'Dreh den Stern mit dem Finger. Darunter liest du, woher der Name kommt.',
    words: 'stern tetraeder lichtkörper thronwagen melchizedek',
    tab: 'Merkaba',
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
    subtitle: 'Ein Zeichen für das, was du gerade brauchst',
    help:
        'Wähle ein Thema wie Ruhe oder Schutz. Du bekommst ein passendes Zeichen mit Anleitung und einer Übung von zwei Minuten. Im zweiten Reiter stehen alle Symbole.',
    words: 'zeichen schutz kultur',
  ),
  'Yoga Asanas': SpiritToolInfo(
    subtitle: '40 Übungen mit Anleitung',
    help:
        'Wähle eine Haltung und folge der Anleitung. Hör auf, wenn etwas weh tut.',
    words: 'körper dehnen sport rücken',
    name: 'Yoga',
  ),
  'Mudras': SpiritToolInfo(
    subtitle: 'Handhaltungen mit Fotos und Anleitung',
    help:
        'Wähle eine Handhaltung. Auf dem Foto siehst du die Finger, darunter steht Schritt für Schritt, wie es geht.',
    words: 'hände finger geste yoga buddha meditation namaste',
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
        'Trage deine Ahnen ein und halte fest, was sich in der Familie wiederholt. Der Stammbaum zeigt alle auf einen Blick. Dazu findest du Rituale.',
    words: 'familie eltern großeltern stammbaum',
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
  'Pflanzen der Visionen': SpiritToolInfo(
    subtitle: 'Rituale, Wirkung, Gefahren',
    help:
        'Ayahuasca, Zauberpilze, Peyote und andere Pflanzen der Schamanen: Geschichte, Wirkung, Gefahren und was in Deutschland erlaubt ist. Ohne Rezepte.',
    words: 'entheogen ayahuasca pilze peyote kaktus rausch pflanze schamane',
    tab: 'Pflanzen',
    leader: 'Schamanen-Reise',
  ),
  'Geburtshoroskop 360°': SpiritToolInfo(
    subtitle: 'Dein Himmel bei der Geburt',
    help:
        'Oben steht, was der Himmel heute für dich bedeutet. Das Rad zeigt, wo Sonne, Mond und Planeten bei deiner Geburt standen. Tippe auf einen Planeten, um mehr zu lesen. Für den Aszendenten brauchst du Geburtszeit und Ort.',
    words:
        'sternzeichen aszendent astrologie planeten nachschlagen lexikon mondknoten lilith chiron geburtsmond',
    name: 'Geburtshoroskop',
    tab: 'Horoskop',
  ),
  'Jahreshoroskop': SpiritToolInfo(
    subtitle: 'Was dein neues Lebensjahr bringt',
    help:
        'Die Seite sucht den Moment, in dem die Sonne an ihren Platz bei deiner Geburt zurückkehrt. Sein Himmel steht für dein Lebensjahr. Mit Geburtszeit und Ort liest du mehr.',
    words: 'solar geburtstag lebensjahr rückkehr aszendent astrologie',
    tab: 'Dein Jahr',
    leader: 'Geburtshoroskop 360°',
  ),
  'Jahresherrscher': SpiritToolInfo(
    subtitle: 'Welcher Planet dein Jahr begleitet',
    help:
        'Mit jedem Geburtstag rückt ein anderes Haus in den Blick. Der Planet dazu heißt Jahresherrscher. Für ihn brauchst du Geburtszeit und Ort, das Haus geht auch ohne.',
    words: 'profektion haus planet geburtstag lebensjahr astrologie aszendent',
    tab: 'Herrscher',
    leader: 'Geburtshoroskop 360°',
  ),
  'Chinesisches Horoskop': SpiritToolInfo(
    subtitle: 'Tierzeichen, Element und vier Säulen',
    help:
        'Aus deinem Geburtstag ergeben sich Tier und Element. Darunter stehen deine Säulen für Jahr, Monat, Tag und Stunde. Für die vierte brauchst du die Geburtszeit.',
    words:
        'china tierzeichen tierkreis element bazi ba zi säulen ratte büffel tiger hase drache schlange pferd ziege affe hahn hund schwein',
    tab: 'China',
    leader: 'Geburtshoroskop 360°',
  ),
  'Maya und Baumkreis': SpiritToolInfo(
    subtitle: 'Dein Maya-Tag und dein Baum',
    help:
        'Dein Geburtstag genügt. Du siehst deinen Tag im alten Kalender der Maya und deinen Baum im Baumkreis.',
    words:
        'tzolkin kin keltisch kelten baumhoroskop baum lebensbaum tageszeichen kalender',
    tab: 'Maya & Baum',
    leader: 'Geburtshoroskop 360°',
  ),
  'Vedisches Horoskop': SpiritToolInfo(
    subtitle: 'Dein Mondhaus und deine Lebensphasen',
    help:
        'In Indien zählt der Mond. Du siehst sein Haus bei deiner Geburt. Mit Geburtszeit liest du auch, welche Phase deines Lebens gerade läuft.',
    words: 'indien indisch jyotish nakshatra mondhaus dasha lebensphase sterne',
    tab: 'Indien',
    leader: 'Geburtshoroskop 360°',
  ),
  'Feng Shui': SpiritToolInfo(
    subtitle: 'Dein Stern und gute Richtungen',
    help:
        'Aus deinem Geburtsjahr ergeben sich dein Stern im Neun-Sterne-Ki und vier gute Himmelsrichtungen. Wähle dafür die Rechnung für Frauen oder Männer.',
    words:
        'kua himmelsrichtung kompass schlafen bett schreibtisch wohnen neun sterne ki china japan',
    tab: 'Feng Shui',
    leader: 'Geburtshoroskop 360°',
  ),
  'Human Design': SpiritToolInfo(
    subtitle: 'Typ, Strategie und 9 Zentren',
    help:
        'Die Karte zeigt deinen Typ und deine Zentren. Sie braucht Geburtsdatum und eine möglichst genaue Geburtszeit.',
    words: 'typ projektor generator manifestor nachschlagen lexikon',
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
  'Binderune': SpiritToolInfo(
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
  'I-Ging Münzwurf': SpiritToolInfo(
    subtitle: '3 Münzen, 64 Zeichen',
    help:
        'Stell eine Frage und wirf die Münzen. Aus sechs Würfen entsteht ein Zeichen mit einer Deutung.',
    words: 'china orakel frage wandlung',
  ),
  'Planeten & Transite': SpiritToolInfo(
    subtitle: 'Was der Himmel heute für dich bedeutet',
    help:
        'Oben stehen die drei stärksten Einflüsse auf dein Geburtshoroskop. Darunter siehst du, wo die Planeten heute stehen.',
    words: 'astrologie merkur rückläufig',
    tab: 'Heute',
  ),
  'Planetenstunden': SpiritToolInfo(
    subtitle: 'Welcher Planet gerade dran ist',
    help:
        'Jede Stunde gehört nach alter Vorstellung einem Planeten. Die Liste gilt für heute und deinen Standort.',
    words: 'stunde uhrzeit zeitpunkt sonne venus mars jupiter saturn merkur',
    tab: 'Stunden',
    leader: 'Planeten & Transite',
  ),
  'Spirituelle Recherche': SpiritToolInfo(
    subtitle: 'Bücher, Studien und Wissen',
    help:
        'Gib ein Thema ein. Die Suche zeigt Bücher, Studien und Artikel und braucht Internet.',
    words: 'buch studie suche lesen',
  ),
  'Dein Altar': SpiritToolInfo(
    subtitle: 'Kerzen, Steine und Fotos aufstellen',
    help:
        'Richte dir einen Tisch ein: Zieh Kerzen, Steine, Blumen und eigene Fotos an ihren Platz. Kerzen kannst du für ein Anliegen anzünden, sie brennen in echter Zeit herunter. Das Licht folgt Tageszeit und Mond.',
    words:
        'altar hausaltar kerze kerzen anzünden steine blumen tuch figur foto andacht gedenken ahnen schrein butsudan herrgottswinkel ritual anliegen',
  ),
  'Ayurveda-Typ': SpiritToolInfo(
    subtitle: 'Vata, Pitta oder Kapha?',
    help:
        'Beantworte 23 kurze Fragen. Danach siehst du deine Mischung und was dir im Alltag guttut.',
    words:
        'ayurveda dosha vata pitta kapha typ test fragebogen konstitution ernährung gewürze indien jahreszeiten morgenroutine',
  ),
  'Einschlafreisen': SpiritToolInfo(
    subtitle: 'Alte Geschichten zum Einschlafen',
    help:
        'Such dir eine Geschichte aus, leg das Handy weg und hör zu. Der Schlaftimer blendet alles leise aus, beim nächsten Mal geht es dort weiter.',
    words:
        'einschlafen einschlafgeschichte gutenachtgeschichte schlafen schlaf nacht märchen mythen hörgeschichte vorlesen entspannung schlaftimer frau holle',
  ),
  'Frühere Leben': SpiritToolInfo(
    subtitle: 'Geführte Reise und bekannte Fälle',
    help:
        'Setz oder leg dich bequem hin und lass dich führen. Du kannst jederzeit sanft zurückkommen und danach aufschreiben, was du gesehen hast.',
    words:
        'frühere leben früheres leben rückführung reinkarnation wiedergeburt vergangenes leben seelenwanderung karma stevenson shanti devi dorothy eady',
  ),
  'Geistführer treffen': SpiritToolInfo(
    subtitle: 'Fünf Landschaften, eine Begegnung',
    help:
        'Wähl eine Landschaft, hör zu und entscheide unterwegs, wohin du gehst. Danach hältst du fest, wer da war.',
    words:
        'geistführer geistfuehrer schutzengel engel begleiter krafttier begegnung seelenführer philemon trance reise innere stimme',
  ),
  'Atem und Herz': SpiritToolInfo(
    subtitle: 'Ruhig atmen, Puls vorher und nachher',
    help:
        'Miss zuerst deinen Puls: Leg dich hin und das Handy flach auf die Brust, oder zähl selbst mit. Dann atmest du einige Minuten im ruhigen Takt und misst noch einmal.',
    words:
        'atem herz puls herzschlag messen herzkohärenz kohärenz atemübung ruhe beruhigen stress entspannen sechs atemzüge brust',
  ),
  'Inneres Kind und Schatten': SpiritToolInfo(
    subtitle: 'Schreibgespräche mit dir selbst',
    help:
        'Wähl ein Thema und antworte in deinen Worten. Alles bleibt auf diesem Handy, und du kannst es jederzeit löschen.',
    words:
        'inneres kind kindheit schatten schattenarbeit jung heilen brief jüngeres ich trauma wut scham gefühle selbstliebe schreiben',
  ),
  'Kaffeesatz und Wachs lesen': SpiritToolInfo(
    subtitle: 'Formen in der Tasse erkennen und deuten',
    help:
        'Fotografiere deine Tasse oder dein gegossenes Wachs und markiere, was du siehst. Die App sagt dir, was alte Bücher dazu schreiben und was die Stelle in der Tasse bedeutet.',
    words:
        'kaffeesatz kaffee teeblätter tee tasse satz lesen wachs wachsgießen bleigießen blei silvester orakel deuten formen symbole foto wahrsagen',
  ),
  'Klartraum-Schule': SpiritToolInfo(
    subtitle: '30 Tage zum bewussten Träumen',
    help:
        'Lies jeden Tag eine kurze Lektion und trag morgens ein, was du noch weißt. Auf Wunsch erinnert dich die App an die Frage: Träume ich?',
    words:
        'klartraum klarträumen luzid lucid luzides träumen traum bewusst träumen mild wbtb wild realitätscheck laberge',
  ),
  'Kraftort in deiner Nähe': SpiritToolInfo(
    subtitle: 'Ein Ort für heute, mit kleiner Übung',
    help:
        'Wähl deinen Ort, dann siehst du die nächsten Kraftorte und einen Vorschlag für heute. Die Route öffnet sich in deiner Karten-App. Eigene Lieblingsplätze kannst du dir auch merken.',
    words:
        'kraftort kraftorte nähe umgebung ausflug heute steinkreis quelle heiliger ort tempel ley linien besuchen route wandern energieort',
  ),
  'Lenormand-Karten': SpiritToolInfo(
    subtitle: '36 klare Bilder, von Tag bis Tafel',
    help:
        'Wähl, wie du legen möchtest, denk an deine Frage und misch die Karten. Tippe auf jede Karte, um mehr zu lesen. Deine Legungen findest du später wieder.',
    words:
        'lenormand karten legen kartenlegen wahrsagen orakel tageskarte große tafel häuser reiter klee schiff herz ring sarg kipper zukunft frage madame',
  ),
  'Lichtkreis': SpiritToolInfo(
    subtitle: 'Zünde ein Licht für jemanden an',
    help:
        'Zünde ein Licht für einen Menschen oder einen Anlass an. Es leuchtet sieben Tage auf der nächtlichen Erde, und andere können mitleuchten. Gespeichert wird nur das Land oder die Region.',
    words:
        'licht lichter kerze anzünden lichtkreis gemeinsam gedenken mitgefühl trauer hoffnung erde nacht welt gemeinschaft mitleuchten',
  ),
  'Meridiane und Druckpunkte': SpiritToolInfo(
    subtitle: '35 Punkte am Körper finden',
    help:
        'Wähl eine Ansicht und tipp auf einen Punkt im Bild. Dort steht, wie du ihn findest und wie lange du drückst.',
    words:
        'meridiane druckpunkte akupressur akupunktur punkte drücken qi organuhr chinesisch tcm kopfschmerzen übelkeit nacken hegu neiguan yintang massage',
  ),
  'Deine Orte auf der Welt': SpiritToolInfo(
    subtitle: 'Wo deine Planetenlinien laufen',
    help:
        'Die Karte zeigt, wo auf der Erde deine Planeten bei der Geburt genau auf- oder untergingen und wo sie am höchsten standen. Tipp auf eine Stadt und lies, was die Deutung nach Jim Lewis dazu sagt.',
    words:
        'astrokartografie astrocartography ortslinien linien weltkarte umziehen auswandern reisen wohnort jim lewis planeten geburt ort land stadt',
  ),
  'Pilgerwege von zu Hause': SpiritToolInfo(
    subtitle: 'Deine Schritte bis nach Santiago',
    help:
        'Such dir einen Pilgerweg aus und geh los. Die App zählt deine Schritte, solange sie offen ist, oder du trägst sie abends ein. An jeder Station warten eine Geschichte und ein Stempel.',
    words:
        'pilgern pilgerweg jakobsweg camino santiago rom via francigena olavsweg norwegen shikoku 88 tempel japan kailash kora tibet wandern gehen schritte schrittzähler stempel pilgerpass',
  ),
  'Qigong und Tai Chi': SpiritToolInfo(
    subtitle: 'Acht Brokate in 5, 10 oder 20 Minuten',
    help:
        'Wähl eine Reihe und die Zeit. Die Stimme sagt jede Bewegung an, der Text zeigt dir den Atem.',
    words:
        'qigong qi gong chi kung tai chi taiji taijiquan acht brokate baduanjin ba duan jin bewegung atem gleichgewicht übung yang stil',
  ),
  'Räuchern': SpiritToolInfo(
    subtitle: 'Harze und Kräuter richtig mischen',
    help:
        'Wähl, wofür du räucherst, und du bekommst eine passende Mischung. Vor dem Ritual gehst du kurz die Sicherheit durch.',
    words:
        'räuchern räucherwerk weihrauch myrrhe salbei beifuß harz kohle raunächte palo santo smudging räucherschale duft reinigung hausreinigung mischung',
  ),
  'Reiki und Handauflegen': SpiritToolInfo(
    subtitle: 'Geführt für dich und andere',
    help:
        'Wähl, für wen die Sitzung ist, welcher Bereich und wie lange. Der Gong sagt dir, wann du die Hände weiterlegst.',
    words:
        'reiki handauflegen hände auflegen heilende hände energie usui hayashi takata lebenskraft entspannung therapeutic touch handposition',
  ),
  'Sigillen': SpiritToolInfo(
    subtitle: 'Aus deinem Wunsch wird ein Zeichen',
    help:
        'Schreib deinen Wunsch auf. Die App streicht doppelte Buchstaben und baut aus dem Rest ein Zeichen, oder du zeichnest es selbst. Dann lädst du es auf, vergisst es und schaust später zurück.',
    words:
        'sigille sigillen siegel wunsch zeichen magie chaosmagie spare buchstaben symbol zeichnen ritual manifestieren aufladen vergessen',
  ),
  'Sternenhimmel live': SpiritToolInfo(
    subtitle: 'Sterne und Planeten über dir',
    help:
        'Wähl deinen Ort und halte das Handy zum Himmel. Tipp auf einen Stern, einen Planeten oder ein Sternbild und lies die Sage dazu. Ohne Kompass schiebst du den Himmel mit dem Finger.',
    words:
        'sterne sternenhimmel sternbild planeten mond sonne himmel nacht milchstraße astronomie sagen mythen großer wagen orion venus jupiter live',
  ),
  'Zeichen im Alltag': SpiritToolInfo(
    subtitle: 'Sammeln, nachlesen, Muster sehen',
    help:
        'Halte fest, was dir begegnet ist. Ab acht Einträgen zählt die App aus, wann sich deine Zeichen häufen.',
    words:
        'zeichen omen 11:11 uhrzeit engelzahlen feder rabe elster synchronizität zufall bedeutung schmetterling kleeblatt fügung doppelte zahlen',
  ),
  'Geheime Versuche mit dem Geist': SpiritToolInfo(
    subtitle: 'CIA-Akten lesen und selbst testen',
    help:
        'Lies die freigegebenen Akten über Fernwahrnehmung, Gateway und Telepathie. Danach testest du selbst: Gedanken übertragen zu zweit oder den Zufall lenken.',
    words:
        'cia stargate fernwahrnehmung remote viewing gateway monroe mkultra telepathie gedankenübertragung gedanken lesen sechster sinn hellsehen psychokinese telekinese kulagina kirlian aura swann price mcmoneagle puthoff princeton pear ganzfeld mars pyramiden zufall test geheim akten sowjetunion',
  ),
  'Unterdrückte Heilmethoden': SpiritToolInfo(
    subtitle: 'Neun Akten, beide Versionen',
    help:
        'Neun Fälle von Tesla bis Hamer mit den echten Papieren. Du liest beide Versionen, beantwortest fünf Fragen und bildest dir dein eigenes Urteil.',
    words:
        'heilmethoden heilung unterdrückt verboten krebs tesla reich orgon wilhelm rife frequenz schauberger wasser lakhovsky gerson hoxsey priore hamer germanische medizin fda patente gericht alternative heilkunde',
  ),
  'Mystiker und Eingeweihte': SpiritToolInfo(
    subtitle: '14 Stimmen, ihre Worte und Übungen',
    help:
        'Lies das Leben von vierzehn Mystikern, schau ihre Worte im alten Buch an und übe mit ihnen. Ein kurzer Test zeigt, wer gerade zu dir spricht.',
    words:
        'mystiker mystik eingeweihte heilige hildegard bingen rumi eckhart teresa avila johannes kreuz böhme rabia milarepa ramakrishna swedenborg blavatsky theosophie gurdjieff steiner anthroposophie crowley sufi weisheit wort des tages test quiz gebet stille',
  ),
};
