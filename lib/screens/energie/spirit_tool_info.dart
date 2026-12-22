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
  'Mondphasen': 'Mondkalender',
  'Erd-Resonanz': 'Erdmagnetfeld heute (Kp-Index)',
  'Jahresherrscher': 'Jahreshoroskop',
  'Tages-Mantra': 'Mantra-Praxis',
  'Körperscan': 'Beschwerden-Liste',
  'Audio-Körperscan': 'Körperreise',
  'Transformation': 'Fortschritt',
  'Vor/Nach-Foto': 'Fortschritt',
  'Epigenetik': 'Fortschritt',
  'Traum-Muster KI': 'Traumdeutung',
  'Klartraum-Schule': 'Traumdeutung',
  'Kristall-Foto-KI': 'Kristalle',
  'Kristall-Finder': 'Kristalle',
  'Kristall-Kombi': 'Kristalle',
  'Geburtsstein-Matcher': 'Kristalle',
  'Meine Kristalle': 'Kristalle',
  'Animierte Geometrie': 'Heilige Geometrie',
  'Merkaba': 'Heilige Geometrie',
};

/// Title of the tool that opens for [title]: old titles of merged or renamed
/// tools lead to the tool that took them in.
String spiritToolZiel(String title) => kMovedSpiritTools[title] ?? title;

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
    subtitle: 'Heute, sieben Tage, Monat und Rituale',
    help:
        'Heute siehst du den Mond, die nächsten sieben Tage und was zu dieser Phase passt. Darunter: Monat, Rituale, Tagebuch und Gartenbau nach Maria Thun mit den echten Sternbildern.',
    words:
        'garten haare schneiden vollmond neumond ritual schlaf woche sieben tage sternbild maria thun aussaat',
    tab: 'Kalender',
  ),
  'Guter Tag': SpiritToolInfo(
    subtitle: 'Wann dein Vorhaben gut passt',
    help:
        'Wähle, was du vorhast. Du siehst drei Tage aus den nächsten 30, die nach Mondphase, Mondzeichen und Wochentag gut passen. Dringendes verschiebst du nie deswegen. Für den besten Tag kann dich das Handy um 8 Uhr erinnern.',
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
  'Wünsche-Rückblick': SpiritToolInfo(
    subtitle: 'Neumond-Wünsche, Sigillen und Binderunen',
    help:
        'Hier stehen deine Neumond-Wünsche, Sigillen und Binderunen-Wochen an einem Ort. Markiere jeden Wunsch als offen, erfüllt oder losgelassen.',
    words:
        'rückblick wunsch erfüllt losgelassen sigille binderune neumond',
    tab: 'Rückblick',
    leader: 'Mondkalender',
  ),
  'Erinnerungen': SpiritToolInfo(
    subtitle: 'Neumond, Vollmond, guter Tag und mehr',
    help:
        'Wähle, woran dich dein Handy erinnern soll: Neumond, Vollmond, starker Transit, guter Tag, Biorhythmus-Wechsel, Ende der Sigillen-Ruhe, 7. Tag der Binderune, 21 Tage Mantra, Pilgerweg oder ein Impuls am Morgen oder Abend. Die Mitteilungen zeigen nichts von dem, was du aufgeschrieben hast.',
    words:
        'erinnerung benachrichtigung wecker mitteilung neumond vollmond',
  ),
  'Erdmagnetfeld heute (Kp-Index)': SpiritToolInfo(
    subtitle: 'Wie unruhig das Erdmagnetfeld ist',
    help:
        'Die Liste zeigt echte Messwerte der NOAA. Ein hoher Kp-Wert heißt, dass das Magnetfeld der Erde stark schwankt. Darunter steht, was die Stufen bedeuten. Die Schumann-Resonanz (etwa 7,8 Hz) messen wir hier nicht. Es gibt dafür keine freie Messquelle.',
    words:
        'schumann sonnensturm polarlicht unruhe schlaf erde erdmagnetfeld kp index noaa magnetfeld',
  ),
  'Mantras': SpiritToolInfo(
    subtitle: '32 Mantras mit Bedeutung',
    help:
        'Wähle ein Mantra und lies Bedeutung und Aussprache. Sprich es leise oder in Gedanken, so oft es dir guttut.',
    words: 'ruhe liebe schutz sanskrit om',
    tab: 'Sammlung',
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
    subtitle: 'Zählkette und Mitsprechen',
    help:
        'Oben steht das Mantra des Tages. Wähle ein Mantra und starte. Tippe nach jeder Wiederholung, die App zählt bis 108 mit. Im Mitsprech-Modus leuchten die Silben im Takt auf. Alle Mantras stehen jetzt in einer Liste.',
    words:
        'mala kette zählen spruch zitat tagesmantra heute mitsprechen silben',
    tab: 'Üben',
    leader: 'Mantras',
  ),
  'Biorhythmus': SpiritToolInfo(
    subtitle: 'Heute und die nächsten 90 Tage',
    help:
        'Die Wellen beginnen am Tag deiner Geburt. Oben heißt viel Kraft, unten heißt Ruhe. Der Biorhythmus ist eine Überlieferung und wissenschaftlich nicht bestätigt. Oben stehen deine Wechseltage der nächsten 30 Tage. Klassisch sind drei Wellen; Intuition, Sinn für Schönes und Innere Ruhe sind als Zusatz gekennzeichnet.',
    words:
        'körper gefühl geist energie müde kraft wechseltag kritischer tag',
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
    words:
        'lebenszahl schicksal name geburtstag lo shu zahlenquadrat',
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
    subtitle: 'Vier Stufen, auch zu deinen eigenen Zahlen',
    help:
        'Beantworte die Fragen und prüfe, wie viel du schon über Zahlen weißt. Vier Stufen, neu: Meine Zahlen mit Fragen zu deinem eigenen Geburtsdatum und Namen. Die Antworten stehen jedes Mal anders. Was du falsch hattest, kommt in der nächsten Runde zuerst wieder.',
    words:
        'lernen test spiel',
    tab: 'Quiz',
    leader: 'Numerologie',
  ),
  'Lo-Shu-Quadrat': SpiritToolInfo(
    subtitle: 'Dein Geburtstag in neun Feldern',
    help:
        'Die Ziffern deines Geburtstags wandern in ein altes Zahlenquadrat. Helle Felder sind deine Stärken, dunkle darfst du üben.',
    words:
        'china magisches quadrat zahlen geburtstag stärken loshu numerologie lebenszahl',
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
        'Archetypen sind Urbilder wie Held oder Weiser. Lies, welche Muster zu dir passen könnten und was sie dir zeigen. Quiz und Berechnung stehen nebeneinander. Die Zuordnung Zahl zu Archetyp ist eine Spielregel der App, das steht jetzt dabei.',
    words:
        'jung persönlichkeit charakter',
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
        'Unter „Heute“ steht das Gesetz des Tages mit einer Aufgabe zum Abhaken. In den anderen Reitern liest du alle sieben Gesetze. Mit Geburtsdatum bekommst du dein eigenes Gesetz für heute, mit Rechenweg. Erledigte Tage werden gezählt.',
    words:
        'kybalion prinzipien weisheit',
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
        'Gib ein Wort oder einen Namen ein. Jeder Buchstabe hat einen Zahlenwert, die Summe wird dir angezeigt. Der Rechner ist jetzt der erste Reiter. Alle 14 Reiter sind geblieben.',
    words:
        'buchstaben name wort hebräisch',
  ),
  'Lernreihen': SpiritToolInfo(
    subtitle: '17 Lernwege, jeden Tag ein Stück',
    help: 'Wähle eine Reihe und lies jeden Tag einen kurzen Abschnitt.',
    words: 'kurs lernen wissen',
  ),
  'Spirit-Profil': SpiritToolInfo(
    subtitle: 'Zahlen, Sterne und Übung auf einer Seite',
    help:
        'Hier steht zusammen, was die Werkzeuge über dich wissen, dazu ein Schritt für diese Woche. Fehlt etwas, führt dich ein Knopf dorthin. Zeigt alle Lehren nebeneinander und zählt, welches Thema wie oft vorkommt.',
    words:
        'bericht profil persönlichkeit',
    name: 'Dein Überblick',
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
        'Stell eine Frage, wähle eine Legung und zieh die Karten. Danach kannst du sie dir deuten lassen. Deine Tageskarte ziehst du unter Tageskarte, eine pro Tag.',
    words:
        'karten zukunft frage liebe',
    name: 'Tarot legen',
    tab: 'Legen',
    leader: 'Tarot',
  ),
  'Tarot-Lexikon': SpiritToolInfo(
    subtitle: 'Alle 78 Karten erklärt',
    help:
        'Suche eine Karte und lies ihre Bedeutung. Im Lernmodus fragt dich die App die Karten ab.',
    words:
        'karten bedeutung nachschlagen lernen abfragen quiz',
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
    subtitle: '{steine} Steine: finden, sammeln, erkennen',
    help:
        'Drei Reiter: Stein finden (nach Wunsch, zwei Steine zusammen, Geburtsstein), deine Sammlung und Foto-Erkennung. Gefundene Steine legst du mit einem Tipp in deine Sammlung. Das Lexikon aller Steine öffnest du oben rechts über das Buch. Steine ersetzen keinen Arzt.',
    words:
        'stein edelstein heilstein schutz liebe welcher zusammen geburtstag sternzeichen besitz kamera bild finden geburtsstein kombi sammlung foto erkennen kristall',
  ),
  'Meditation': SpiritToolInfo(
    subtitle: 'Stille, Absicht und Wim-Hof',
    help:
        'Wähle eine Meditation und die Dauer (3 bis 60 Minuten). Bei einer eigenen Meditation führt dich deine Absicht durch die Schritte. Die Wim-Hof-Atmung mit Rundenzähler findest du hier ebenfalls.',
    words:
        'ruhe stress entspannen schlaf timer wim hof runden absicht dauer',
    tab: 'Stille',
  ),
  'Audio-Meditation': SpiritToolInfo(
    subtitle: 'Meditationen zum Zuhören',
    help: 'Wähle eine Meditation, mach es dir bequem und hör zu.',
    words: 'ruhe stress entspannen schlaf stimme angst',
    tab: 'Geführt',
    leader: 'Meditation',
  ),
  'Deine Praxis': SpiritToolInfo(
    subtitle: 'Serie, Minuten und Lieblingsübungen',
    help:
        'Hier siehst du alle Übungen, die du gemacht hast: wie viele Tage in Folge, wie viele Minuten je Woche, welche Übungen du am liebsten machst und wie sich deine Stimmung vorher und nachher verändert hat. Deine Übungsdaten bleiben auf deinem Handy.',
    words:
        'praxis serie statistik übersicht minuten stimmung tagebuch fortschritt',
  ),
  'Aura-Quiz': SpiritToolInfo(
    subtitle: '12 Fragen zu deiner Aura-Farbe',
    help:
        'Beantworte zwölf Fragen nach Gefühl. Das Ergebnis ist eine Deutung deiner Antworten, keine Messung.',
    words: 'farbe test ausstrahlung',
  ),
  'Frequenzen': SpiritToolInfo(
    subtitle: 'Töne zum Entspannen',
    help:
        'Wähle einen Ton und stell die Lautstärke leise ein. Für binaurale Töne brauchst du Kopfhörer. Die sieben Chakra-Töne sind die Solfeggio-Töne 396 bis 963 Hz; jeder Ton steht nur noch einmal in der Liste.',
    words:
        'musik solfeggio 432 528 schlaf ruhe klang',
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
    subtitle: 'Formen ansehen und selbst bauen',
    help:
        'Zwei Reiter: Unter Formen ansehen entsteht jede Form Linie für Linie, auch in 3D; die Merkaba ist eine davon, mit dem Knopf „Woher der Name Merkaba kommt“. Unter Selbst bauen baust du die Formen Schritt für Schritt auf. Oben rechts geht es zur Lernreihe.',
    words:
        'blume des lebens muster kreis metatron stern tetraeder lichtkörper thronwagen melchizedek merkaba animiert 3d bauen',
  ),
  'Erdung': SpiritToolInfo(
    subtitle: '10 Übungen zum Ankommen',
    help:
        'Such dir eine Übung aus, wähl die Dauer und folge den Schritten. Die Uhr führt dich, Pause und Schritt vor/zurück gehen jederzeit.',
    words:
        'ruhe stress angst natur boden waldbaden barfuß 5-4-3-2-1',
  ),
  'Fortschritt': SpiritToolInfo(
    subtitle: 'Check-in, Fotos und Gewohnheiten',
    help:
        'Drei Reiter: Im Check-in bewertest du fünf Lebensbereiche und siehst in Worten, was bei dir zusammenhängt. Unter Fotos stellst du zwei Bilder nebeneinander, der KI-Vergleich bleibt gespeichert. Unter Gewohnheiten such dir eine gesunde Gewohnheit aus. Das ersetzt keinen Arzt.',
    words:
        'ziele veränderung wachstum kurve bild kamera vergleich gene gesundheit ernährung schlaf epigenetik transformation vorher nachher foto fortschritt check-in gewohnheit',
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
        'Wähle eine Handhaltung. Auf dem Foto siehst du die Finger, darunter steht Schritt für Schritt, wie es geht. Unter jeder Handhaltung kannst du sie mit Uhr halten (3 bis 15 Minuten), ein ruhiger Atemtakt hilft dabei.',
    words:
        'hände finger geste yoga buddha meditation namaste',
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
    subtitle: 'Träume deuten, Muster sehen, klar träumen',
    help:
        'Schreib deinen Traum auf und sieh, wofür seine Bilder stehen können. Unter Muster findest du, was wiederkehrt, auf Wunsch mit KI (nur nach deiner Zustimmung). Unter Klartraum lernst du in 30 Tagen bewusst zu träumen.',
    words:
        'traum schlaf nacht albtraum jung muster wiederkehrend klartraum klarträumen luzid lucid luzides träumen bewusst mild wbtb wild realitätscheck laberge',
    tab: 'Deuten',
  ),
  'Beschwerden-Liste': SpiritToolInfo(
    subtitle: 'Beschwerden und Chakren',
    help:
        'Kreuz an, wo es im Körper drückt oder zieht. Die Liste zeigt, was am häufigsten angekreuzt war, und die Chakra-Zuordnung aus der Tradition. Sie ersetzt keinen Arzt. Für eine geführte Reise durch den Körper nimm die Körperreise.',
    words:
        'schmerz körper symptom kopfweh beschwerden liste ankreuzen körperscan',
    tab: 'Beschwerden',
    leader: 'Körperreise',
  ),
  'Körperreise': SpiritToolInfo(
    subtitle: 'Eine Stimme führt dich durch den Körper',
    help:
        'Eine Stimme führt dich langsam von den Füßen bis zum Kopf. Pause, Schritt vor und zurück jederzeit. Vorher und nachher fragt die App kurz nach deiner Stimmung.',
    words:
        'entspannen schlaf stress stimme körperreise body scan körperscan achtsamkeit',
    tab: 'Körperreise',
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
        'Wähle ein Tempo und eine Dauer. Danach kannst du aufschreiben, was du erlebt hast. Unter Leitfäden kannst du eine geführte Reise direkt starten; die Schritte erscheinen während der Trommel auf dem Bildschirm.',
    words:
        'trommeln rhythmus trance',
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
        'Oben steht, was der Himmel heute für dich bedeutet. Das Rad zeigt, wo Sonne, Mond und Planeten bei deiner Geburt standen. Tippe auf einen Planeten, um mehr zu lesen. Für den Aszendenten brauchst du Geburtszeit und Ort. Unter den Planeten steht die Liste der Aspekte mit Orbis. Tippst du ein anderes Datum ein, wählst du auch den Geburtsort neu.',
    words:
        'sternzeichen aszendent astrologie planeten nachschlagen lexikon mondknoten lilith chiron geburtsmond aspekt orbis trigon quadrat opposition konjunktion sextil',
    name: 'Geburtshoroskop',
    tab: 'Horoskop',
  ),
  'Jahreshoroskop': SpiritToolInfo(
    subtitle: 'Dein neues Jahr und dein Jahresherrscher',
    help:
        'Zwei Reiter: Dein neues Jahr (der Himmel, wenn die Sonne an ihren Platz zurückkehrt) und Jahresherrscher (welches Haus und welcher Planet nach deinem Alter dran sind, und wo dieser Planet gerade steht). Ohne Geburtszeit nennen wir kein Haus der Sonne.',
    words:
        'solar geburtstag lebensjahr rückkehr aszendent astrologie profektion haus planet',
    tab: 'Dein Jahr',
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
    help:
        'Wähle ein Thema und lies oder hör die Sätze. Gespeicherte Sätze findest du unten wieder und kannst sie mit deiner eigenen Stimme einsprechen.',
    words:
        'selbstliebe mut angst erfolg positiv',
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
        'Oben stehen die drei stärksten Einflüsse auf dein Geburtshoroskop. Darunter siehst du, wo die Planeten heute stehen. Unter Finsternisse stehen die Sonnen- und Mondfinsternisse; sie reichen bis 2030. Was zur Mondphase passt, findest du im Mondkalender.',
    words:
        'astrologie merkur rückläufig finsternis sonnenfinsternis mondfinsternis',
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
        'Gib ein Thema ein. Zuerst siehst du, was es dazu in deiner Bibliothek gibt, ohne Internet. Die Suche im Netz zeigt dazu Bücher, Studien und Artikel.',
    words:
        'buch studie suche lesen bibliothek bücher',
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
  'Atemmeister': SpiritToolInfo(
    subtitle: 'Sechs Atemrhythmen mit Ton und Vibration',
    help:
        'Eine Kugel zeigt dir, wann du einatmest, hältst und ausatmest – jetzt auch echtes 4-7-8 zum Einschlafen und der Viereck-Atem. Wähle Runden oder Minuten. Auf Wunsch Klangschale, Vibration und Stimme. Hör auf, wenn dir schwindlig wird.',
    words:
        'atem atmen atemübung ruhe entspannen 4-7-8 kohärent rhythmus viereck box breathing einschlafen klangschale vibration',
    tab: 'Atmen',
  ),
  'Atem anhalten': SpiritToolInfo(
    subtitle: 'Frei, CO2- und O2-Tabelle',
    help:
        'Übe das Anhalten frei mit Bestzeit, oder mit Übungstabellen aus deiner Bestzeit. Nur sitzend oder liegend und nie im oder am Wasser. Höchstens eine Tabelle am Tag.',
    words:
        'atem luft anhalten co2 toleranz timer bestzeit tabelle o2 apnoe training',
    tab: 'Anhalten',
    leader: 'Atemmeister',
  ),
  'Realitäts-Architekt': SpiritToolInfo(
    subtitle: 'Ein Ziel in sechs Schritten',
    help:
        'Du fasst ein Ziel in sechs Schritten in Worte und stellst es dir genau vor.',
    words:
        'ziel ziele manifestation manifestieren wunsch vorstellung visualisieren',
  ),
  'Mystiker und Eingeweihte': SpiritToolInfo(
    subtitle: '14 Stimmen, ihre Worte und Übungen',
    help:
        'Lies das Leben von vierzehn Mystikern, schau ihre Worte im alten Buch an und übe mit ihnen. Ein kurzer Test zeigt, wer gerade zu dir spricht.',
    words:
        'mystiker mystik eingeweihte heilige hildegard bingen rumi eckhart teresa avila johannes kreuz böhme rabia milarepa ramakrishna swedenborg blavatsky theosophie gurdjieff steiner anthroposophie crowley sufi weisheit wort des tages test quiz gebet stille',
  ),
};
