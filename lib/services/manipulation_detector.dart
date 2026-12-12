// Manipulations-Detektor: finds typical pressure techniques in a text
// (advert, speech, chat message) and links each to the lesson that explains
// how to protect yourself. Runs on the phone, works offline, stores nothing.
//
// The result is a hint, not a proof: words like "sofort" can be harmless.
// That is why every finding shows the exact place, so the reader decides.

/// A lesson that explains a technique: teaching id and lesson index.
class LessonLink {
  const LessonLink(this.lehreId, this.index, this.titleHint);

  final String lehreId;
  final int index;

  /// A word the lesson title contains; the tests check the link with it.
  final String titleHint;
}

/// One pressure technique the detector knows.
class Technique {
  const Technique({
    required this.id,
    required this.name,
    required this.explain,
    required this.protect,
    required this.answer,
    required this.patterns,
    required this.lessons,
    this.minHits = 1,
  });

  final String id;
  final String name;

  /// What the technique does, in one or two sentences.
  final String explain;

  /// How to protect yourself.
  final String protect;

  /// A calm answer you can give.
  final String answer;

  /// Regular expressions (case-insensitive). A pattern starts at a word.
  final List<String> patterns;

  final List<LessonLink> lessons;

  /// How many places are needed before the technique counts. Words like
  /// "immer" are normal once; only many of them in a short text are a sign.
  final int minHits;
}

/// A place in the text where a technique shows.
class Hit {
  const Hit(this.start, this.end);
  final int start;
  final int end;
}

/// A place to underlay in the text, with the technique it belongs to.
/// (A class, not a named record: those break the web build, see
/// scripts/check_dart_records.py.)
class Mark {
  const Mark(this.hit, this.technique);
  final Hit hit;
  final Technique technique;
}

/// One technique found, with all its places.
class Finding {
  const Finding(this.technique, this.hits, {this.fromAi = false, this.reason});

  final Technique technique;
  final List<Hit> hits;

  /// Found by the AI second look, not by the word rules.
  final bool fromAi;

  /// Why the AI thinks so, in its own words.
  final String? reason;
}

/// How much pressure a text carries overall.
enum PressureLevel { none, some, much }

class DetectorResult {
  const DetectorResult(this.text, this.findings);

  final String text;
  final List<Finding> findings;

  PressureLevel get level => findings.isEmpty
      ? PressureLevel.none
      : findings.length >= 3
          ? PressureLevel.much
          : PressureLevel.some;

  /// All places, sorted and without overlaps, each with its technique.
  /// The first technique wins where places overlap.
  List<Mark> get marks {
    final all = [
      for (final f in findings)
        for (final h in f.hits) Mark(h, f.technique),
    ]..sort((a, b) => a.hit.start.compareTo(b.hit.start));
    final out = <Mark>[];
    var end = 0;
    for (final m in all) {
      if (m.hit.start < end) continue;
      out.add(m);
      end = m.hit.end;
    }
    return out;
  }

  /// Adds what the AI found; techniques found twice keep the word places
  /// and gain the AI's places and reason.
  DetectorResult withAi(List<Finding> ai) {
    final byId = {for (final f in findings) f.technique.id: f};
    for (final a in ai) {
      final own = byId[a.technique.id];
      if (own == null) {
        byId[a.technique.id] = a;
      } else {
        final hits = [...own.hits];
        for (final h in a.hits) {
          if (!hits.any((x) => x.start < h.end && h.start < x.end)) {
            hits.add(h);
          }
        }
        hits.sort((x, y) => x.start.compareTo(y.start));
        byId[a.technique.id] = Finding(own.technique, hits,
            fromAi: false, reason: a.reason ?? own.reason);
      }
    }
    return DetectorResult(text, _ordered(byId.values));
  }
}

List<Finding> _ordered(Iterable<Finding> found) {
  final order = {
    for (var i = 0; i < techniques.length; i++) techniques[i].id: i
  };
  return found.toList()
    ..sort((a, b) {
      final c = b.hits.length.compareTo(a.hits.length);
      return c != 0
          ? c
          : order[a.technique.id]!.compareTo(order[b.technique.id]!);
    });
}

// Letters of any script, so "Übertreibung" counts as one word.
const _wordStart = r'(?<![\p{L}\p{N}])';

/// Longest text the detector reads; longer texts are cut.
const maxDetectorText = 6000;

/// Finds the techniques in [input]. Pure and fast, no network.
DetectorResult detectManipulation(String input) {
  final text = input.length > maxDetectorText
      ? input.substring(0, maxDetectorText)
      : input;
  final found = <Finding>[];
  for (final t in techniques) {
    final hits = <Hit>[];
    for (final p in t.patterns) {
      final re =
          RegExp('$_wordStart(?:$p)', caseSensitive: false, unicode: true);
      for (final m in re.allMatches(text)) {
        if (m.end == m.start) continue;
        if (hits.any((h) => h.start < m.end && m.start < h.end)) continue;
        hits.add(Hit(m.start, m.end));
      }
    }
    if (t.id == 'wiederholung') hits.addAll(_repeats(text, hits));
    if (t.id == 'gefuehl') hits.addAll(_shouting(text, hits));
    if (hits.length >= t.minHits) {
      hits.sort((a, b) => a.start.compareTo(b.start));
      found.add(Finding(t, hits));
    }
  }
  return DetectorResult(text, _ordered(found));
}

// Common words that repeat in every text and say nothing.
const _plain = {
  'nicht',
  'diese',
  'dieser',
  'dieses',
  'einen',
  'einem',
  'einer',
  'eines',
  'haben',
  'werden',
  'wurde',
  'wurden',
  'sind',
  'auch',
  'aber',
  'oder',
  'schon',
  'noch',
  'mehr',
  'immer',
  'sein',
  'ihre',
  'ihren',
  'unser',
  'unsere',
  'deine',
  'deinen',
  'meine',
  'meinen',
  'wenn',
  'dann',
  'denn',
  'weil',
  'damit',
  'durch',
  'heute',
  'jetzt',
  'alles',
  'allen',
  'alle',
  'können',
  'kannst',
  'müssen',
  'sollte',
  'sollen',
  'wollen',
  'würde',
  'wieder',
  'gegen',
  'zwischen',
  'unter',
  'über',
  'nach',
  'ohne',
  'sehr',
};

/// The same long word three times or more: the message is hammered in.
List<Hit> _repeats(String text, List<Hit> taken) {
  final words = RegExp(r'[\p{L}]{6,}', unicode: true).allMatches(text).toList();
  final count = <String, List<RegExpMatch>>{};
  for (final w in words) {
    final k = w.group(0)!.toLowerCase();
    if (_plain.contains(k)) continue;
    count.putIfAbsent(k, () => []).add(w);
  }
  final out = <Hit>[];
  for (final list in count.values) {
    if (list.length < 3) continue;
    for (final m in list) {
      final h = Hit(m.start, m.end);
      if (!taken.any((x) => x.start < h.end && h.start < x.end)) out.add(h);
    }
  }
  return out;
}

/// Words in capitals and stacked exclamation marks: shouting in writing.
List<Hit> _shouting(String text, List<Hit> taken) {
  final out = <Hit>[];
  final caps = RegExp(r'(?<![\p{L}])[\p{Lu}]{4,}(?![\p{L}])', unicode: true)
      .allMatches(text)
      .toList();
  // A single capital word is often a name (NASA, EU), two or more are not.
  if (caps.length >= 2) {
    for (final m in caps) {
      out.add(Hit(m.start, m.end));
    }
  }
  for (final m in RegExp(r'[!?]{3,}').allMatches(text)) {
    out.add(Hit(m.start, m.end));
  }
  return [
    for (final h in out)
      if (!taken.any((x) => x.start < h.end && h.start < x.end)) h,
  ];
}

/// Every technique, in the order shown when two are found equally often.
const techniques = <Technique>[
  Technique(
    id: 'zeitdruck',
    name: 'Zeitdruck',
    explain: 'Du sollst dich schnell entscheiden. Wer sich beeilt, vergleicht '
        'nicht und denkt weniger nach.',
    protect: 'Gute Angebote halten auch bis morgen. Entscheide nie in dem '
        'Moment, in dem du gedrängt wirst.',
    answer: 'Ich entscheide morgen. Wenn es dann weg ist, ist das in Ordnung.',
    patterns: [
      r'nur (?:noch )?heute',
      r'sofort',
      r'letzte chance',
      r'innerhalb (?:von |der nächsten )?\d+ ?(?:stunden|std\.?|minuten|min\.?)',
      r'(?:läuft|endet) (?:heute|morgen|bald|um mitternacht)',
      r'(?:läuft|endet) in \d+',
      r'jetzt (?:handeln|zugreifen|kaufen|bestellen|sichern|anmelden|buchen)',
      r'umgehend',
      r'beeil\p{L}*',
      r'nicht (?:lange|zu lange) (?:warten|überlegen|zögern)',
      r'zögern sie nicht',
      r'zöger nicht',
      r'nur (?:für )?kurze zeit',
      r'countdown',
      r'bevor es zu spät ist',
    ],
    lessons: [
      LessonLink('hebel_ueberzeugung', 5, 'Knappheit'),
      LessonLink('verhandeln', 7, 'Harte Taktiken'),
    ],
  ),
  Technique(
    id: 'knappheit',
    name: 'Künstlich knapp',
    explain: 'Was selten wirkt, wollen wir mehr. Oft stimmt die Zahl nicht '
        'oder bleibt tagelang gleich.',
    protect: 'Frag dich: Würde ich es auch wollen, wenn es genug davon gäbe?',
    answer: 'Wenn es weg ist, finde ich etwas anderes.',
    patterns: [
      r'nur noch (?:\d+|wenige|ein|eine|zwei|drei)',
      r'solange (?:der )?vorrat',
      r'fast (?:ausverkauft|vergriffen|weg)',
      r'limitiert\p{L}*',
      r'(?:letzte|letzten) (?:plätze|exemplare|stücke|tickets)',
      r'\d+ (?:personen|leute|menschen|nutzer) (?:sehen|schauen|betrachten|haben gerade)',
      r'sehr gefragt',
      r'exklusiv\p{L}*',
      r'nur für (?:ausgewählte|wenige)',
    ],
    lessons: [LessonLink('hebel_ueberzeugung', 5, 'Knappheit')],
  ),
  Technique(
    id: 'sozial',
    name: 'Alle machen das',
    explain: 'Dass viele etwas tun, soll beweisen, dass es richtig ist. '
        'Niemand möchte allein dastehen.',
    protect: 'Viele können sich irren. Frag nach dem Grund, nicht nach der '
        'Zahl.',
    answer: 'Kann sein. Mich interessiert, ob es für mich passt.',
    patterns: [
      r'alle (?:machen|haben|anderen|wissen|kaufen|nutzen)',
      r'jeder (?:weiß|macht|hat|kennt)',
      r'(?:tausende|millionen|hunderttausende) (?:von )?(?:kunden|menschen|nutzern?|deutschen|zufriedenen)',
      r'\d[\d.]* (?:zufriedene|begeisterte) (?:kunden|nutzer)',
      r'bestseller',
      r'nur du nicht',
      r'die meisten (?:menschen|leute|deutschen)',
      r'(?:schon|bereits) über \d[\d.]* ',
    ],
    lessons: [
      LessonLink('hebel_ueberzeugung', 2, 'Soziale Bestätigung'),
      LessonLink('le_bon_massen', 2, 'Ansteckung'),
    ],
  ),
  Technique(
    id: 'autoritaet',
    name: 'Wichtig auftreten',
    explain: 'Ein Titel, ein Amt oder „Experten“ wirken wie ein Beweis. '
        'Ohne Namen und Quelle sind sie keiner.',
    protect: 'Frag: Wer genau? Wo kann ich das nachlesen?',
    answer: 'Welcher Experte ist das? Schicken Sie mir bitte die Quelle.',
    patterns: [
      r'experten (?:sagen|bestätigen|empfehlen|warnen|sind sich einig)',
      r'ärzte (?:empfehlen|raten|warnen)',
      r'wissenschaftlich (?:bewiesen|belegt|bestätigt|erwiesen)',
      r'studien (?:zeigen|belegen|beweisen)',
      r'im auftrag (?:von|der|des)',
      r'vom amt',
      r'behörde',
      r'offizielle mitteilung',
      r'klinisch getestet',
      r'von (?:ärzten|experten) empfohlen',
    ],
    lessons: [
      LessonLink('hebel_ueberzeugung', 4, 'Autorität'),
      LessonLink('schopenhauer_recht', 7, 'Autorität'),
    ],
  ),
  Technique(
    id: 'angst',
    name: 'Angst machen',
    explain: 'Wer Angst hat, tut schnell, was verlangt wird. Banken und '
        'Polizei fragen nie per Nachricht nach Geheimzahl oder Überweisung.',
    protect: 'Erst durchatmen. Dann selbst bei der echten Stelle anrufen, '
        'mit der Nummer, die du kennst.',
    answer: 'Ich melde mich selbst bei meiner Bank.',
    patterns: [
      r'gesperrt',
      r'sperrung',
      r'mahnung',
      r'inkasso',
      r'haftbefehl',
      r'(?:große |akute )?gefahr',
      r'verlieren sie',
      r'verlierst du',
      r'verdächtig\p{L}*',
      r'konto (?:verifizieren|bestätigen)',
      r'katastroph\p{L}*',
      r'droht',
      r'drohen',
      r'warnung',
      r'(?:letzte|dringende) aufforderung',
    ],
    lessons: [
      LessonLink('rhetorik_aristoteles', 1, 'Pathos'),
      LessonLink('le_bon_massen', 0, 'Gefühl'),
    ],
  ),
  Technique(
    id: 'schmeichelei',
    name: 'Lob mit Absicht',
    explain: 'Erst kommt ein Lob, dann die Bitte. Nach einem Lob fällt ein '
        'Nein schwerer.',
    protect: 'Freu dich über das Lob, und prüf die Bitte so, als wäre es '
        'nicht gekommen.',
    answer: 'Danke, das freut mich. Was genau brauchst du von mir?',
    patterns: [
      r'nur du kannst',
      r'du bist (?:die|der) einzige',
      r'sie sind (?:die|der) einzige',
      r'so viel besser als',
      r'ausgewählt\p{L}*',
      r'(?:ganz )?besondere[rn]? (?:kunde|kundin|kunden|mensch)',
      r'für jemanden wie (?:dich|sie)',
      r'(?:du verdienst|sie verdienen) es',
      r'kluge (?:menschen|leute|käufer|anleger)',
      r'gratulation',
      r'herzlichen glückwunsch',
    ],
    lessons: [
      LessonLink('hebel_ueberzeugung', 3, 'Sympathie'),
      LessonLink('machiavelli_fuerst', 5, 'Schmeichler'),
    ],
  ),
  Technique(
    id: 'schuld',
    name: 'Schuldgefühl',
    explain: 'Alte Hilfe wird zur Rechnung. Du sollst zustimmen, um dich '
        'nicht schlecht zu fühlen.',
    protect: 'Dankbarkeit ist keine Schuld. Du darfst trotzdem Nein sagen.',
    answer: 'Ich bin dir dankbar. Und heute geht es trotzdem nicht.',
    patterns: [
      r'nach allem,? was',
      r'enttäuscht von dir',
      r'im stich',
      r'wegen dir',
      r'deinetwegen',
      r'wenn du mich (?:wirklich )?lieben',
      r'undankbar',
      r'ich habe (?:so viel |alles )?für dich',
      r'das bist du mir schuldig',
    ],
    lessons: [LessonLink('hebel_ueberzeugung', 0, 'Gegenseitigkeit')],
  ),
  Technique(
    id: 'geschenk',
    name: 'Geschenk mit Haken',
    explain: 'Nach einem Geschenk möchten wir etwas zurückgeben. Wer etwas '
        'gratis anbietet, will oft später mehr.',
    protect: 'Nimm Geschenke an, wenn nichts daran hängt. Lies, was danach '
        'kommt.',
    answer: 'Danke. Kaufen möchte ich heute nichts.',
    patterns: [
      r'gratis',
      r'geschenkt',
      r'(?:sie haben|du hast) gewonnen',
      r'gutschein',
      r'umsonst',
      r'prämie',
      r'kostenlos\p{L}*',
      r'als dankeschön',
    ],
    lessons: [
      LessonLink('hebel_ueberzeugung', 0, 'Gegenseitigkeit'),
      LessonLink('48_gesetze', 39, 'Gratis'),
    ],
  ),
  Technique(
    id: 'kleinebitte',
    name: 'Erst klein, dann groß',
    explain: 'Wer einmal ja gesagt hat, sagt leichter noch einmal ja. Darum '
        'kommt die kleine Bitte zuerst.',
    protect: 'Prüf jede Bitte einzeln. Ein Ja von vorhin verpflichtet zu '
        'nichts.',
    answer: 'Das ist jetzt eine andere Frage. Da sage ich nein.',
    patterns: [
      r'nur (?:ganz )?kurz',
      r'nur eine kleine',
      r'nur (?:einen|ein paar) klicks?',
      r'dauert nur (?:eine|\d+) (?:minute|minuten|sekunden)',
      r'kostenlos testen',
      r'probeabo',
      r'unverbindlich',
      r'jederzeit kündbar',
    ],
    lessons: [LessonLink('hebel_ueberzeugung', 1, 'Verpflichtung')],
  ),
  Technique(
    id: 'falschewahl',
    name: 'Falsche Wahl',
    explain: 'Du bekommst nur zwei Möglichkeiten, und beide passen dem '
        'anderen. Die dritte wird verschwiegen.',
    protect: 'Frag: Welche Möglichkeiten gibt es noch? Muss es überhaupt '
        'sein?',
    answer: 'Es gibt noch eine dritte Möglichkeit. Reden wir darüber?',
    patterns: [
      r'entweder\b[^.!?\n]{1,80}?\boder',
      r'wer nicht für uns',
      r'wenn du nicht für',
      r'du hast die wahl',
      r'sonst ist es aus',
      r'es gibt nur zwei',
      r'(?:alternativlos|keine alternative)',
    ],
    lessons: [
      LessonLink('48_gesetze', 30, 'Wahlmöglichkeiten'),
      LessonLink('le_bon_massen', 8, 'Schwarz-Weiß'),
    ],
  ),
  Technique(
    id: 'verdrehen',
    name: 'Verdrehen',
    explain: 'Was du erlebt hast, wird abgestritten oder kleingeredet. '
        'Passiert das oft, zweifelst du an dir selbst.',
    protect: 'Vertrau deiner Erinnerung. Schreib wichtige Dinge kurz auf.',
    answer: 'Ich habe es anders in Erinnerung, und dabei bleibe ich.',
    patterns: [
      r'(?:das )?bildest du dir (?:nur )?ein',
      r'du bildest dir (?:das )?(?:nur )?ein',
      r'(?:das )?(?:habe ich|hab ich) nie gesagt',
      r'(?:du bist|sie sind) (?:viel )?zu empfindlich',
      r'(?:du )?übertreibst',
      r'stell dich nicht so an',
      r'war (?:doch )?nur (?:ein )?spaß',
      r'du spinnst',
    ],
    lessons: [LessonLink('rhetorik_aristoteles', 7, 'Tricks')],
  ),
  Technique(
    id: 'angriff',
    name: 'Angriff auf die Person',
    explain: 'Statt auf das Argument zu antworten, wird der Mensch '
        'herabgesetzt. Das ersetzt keine Begründung.',
    protect: 'Frag zurück: Und was ist dein Argument zur Sache?',
    answer: 'Lass uns bei der Sache bleiben.',
    patterns: [
      r'idiot\p{L}*',
      r'versager\p{L}*',
      r'lügner\p{L}*',
      r'(?:dumm|blöd|naiv)\p{L}*',
      r'gutmensch\p{L}*',
      r'schwurbler\p{L}*',
      r'verschwörungstheoretiker\p{L}*',
      r'(?:wer so etwas|wer sowas|wer das) (?:glaubt|sagt|wählt)',
      r'typisch (?:frau|mann|links|rechts)',
    ],
    lessons: [
      LessonLink('schopenhauer_recht', 10, 'Person'),
      LessonLink('schopenhauer_recht', 8, 'Etikett'),
    ],
  ),
  Technique(
    id: 'schwarzweiss',
    name: 'Übertreibung und Schwarz-Weiß',
    explain: 'Alles ist ganz oder gar nicht, immer oder nie. Die Welt hat '
        'mehr Zwischentöne, als solche Sätze zugeben.',
    protect: 'Frag: Wirklich immer? Wirklich alle? Gibt es Ausnahmen?',
    answer: 'Das ist mir zu pauschal. Gibt es Beispiele, die nicht passen?',
    patterns: [
      r'immer(?![\p{L}])',
      r'niemals',
      r'nie(?![\p{L}])',
      r'ausnahmslos',
      r'(?:absolut|komplett|total|völlig) (?:sicher|klar|unmöglich|falsch|richtig)',
      r'100 ?%',
      r'hundertprozentig',
      r'ohne (?:jeden )?zweifel',
      r'(?:der|die|das) (?:einzig wahre|beste der welt)',
      r'keiner(?![\p{L}])',
      r'niemand(?![\p{L}])',
    ],
    minHits: 3,
    lessons: [LessonLink('le_bon_massen', 8, 'Schwarz-Weiß')],
  ),
  Technique(
    id: 'wirgegendie',
    name: 'Wir gegen die',
    explain: 'Die Welt wird in „wir“ und „die“ geteilt. Ein gemeinsamer Feind '
        'schweißt zusammen und ersetzt das Nachdenken.',
    protect: 'Frag: Wer genau ist „die“? Sind wirklich alle so?',
    answer: 'Ich sehe da einzelne Menschen, keine Gruppe.',
    patterns: [
      r'die da oben',
      r'(?:die|diese) (?:elite|eliten|mächtigen|systemmedien|altparteien|lügenpresse)',
      r'(?:unser|unsere|unseres) (?:volk|land zurück)',
      r'(?:echte|wahre) (?:patrioten|deutsche|gläubige|frauen|männer)',
      r'wir (?:normalen|echten|kleinen) leute',
      r'(?:feinde|verräter) (?:des|unseres) volkes',
      r'volksverräter\p{L}*',
    ],
    lessons: [
      LessonLink('hebel_ueberzeugung', 6, 'Einheit'),
      LessonLink('le_bon_massen', 5, 'Losungen'),
    ],
  ),
  Technique(
    id: 'wiederholung',
    name: 'Behauptung und Wiederholung',
    explain: 'Was oft genug gesagt wird, fühlt sich wahr an. Eine '
        'Wiederholung ist aber kein Beleg.',
    protect: 'Zähle die Belege, nicht die Wiederholungen.',
    answer: 'Das habe ich jetzt oft gehört. Wo ist der Beleg?',
    patterns: [
      r'fakt ist',
      r'die wahrheit ist',
      r'es ist (?:doch )?(?:klar|offensichtlich|eindeutig)',
      r'das weiß (?:doch )?jeder',
      r'tatsache ist',
    ],
    lessons: [LessonLink('le_bon_massen', 6, 'Wiederholung')],
  ),
  Technique(
    id: 'gefuehl',
    name: 'Gefühl statt Gründe',
    explain: 'Starke Wörter, Großbuchstaben und viele Ausrufezeichen wecken '
        'Empörung oder Begeisterung. Der Grund fehlt oft.',
    protect: 'Lies den Satz ohne die lauten Wörter. Was bleibt übrig?',
    answer: 'Was genau ist passiert, ganz nüchtern?',
    patterns: [
      r'schockierend\p{L}*',
      r'skandal\p{L}*',
      r'unfassbar\p{L}*',
      r'ungeheuerlich\p{L}*',
      r'empörend\p{L}*',
      r'wahnsinn\p{L}*',
      r'horror\p{L}*',
      r'unglaublich\p{L}*',
      r'sensationell\p{L}*',
    ],
    minHits: 2,
    lessons: [
      LessonLink('le_bon_massen', 0, 'Gefühl'),
      LessonLink('rhetorik_aristoteles', 1, 'Pathos'),
    ],
  ),
  Technique(
    id: 'versprechen',
    name: 'Zu schön, um wahr zu sein',
    explain: 'Große Gewinne, schnelle Heilung, kein Risiko: Das spricht '
        'Wünsche an, nicht den Verstand.',
    protect: 'Je größer das Versprechen, desto genauer prüfen. Echtes Geld '
        'und echte Heilung gibt es nicht ohne Haken.',
    answer: 'Klingt toll. Ich lasse es von jemandem prüfen, dem ich vertraue.',
    patterns: [
      r'garantiert',
      r'ohne (?:jedes )?risiko',
      r'risikofrei',
      r'über nacht',
      r'schnell reich',
      r'passives? einkommen',
      r'\d+ ?% (?:rendite|gewinn|zinsen)',
      r'geheimtipp',
      r'wunder\p{L}*',
      r'heilt (?:alles|krebs|sofort)',
      r'(?:abnehmen|reich werden) ohne',
      r'verdoppel\p{L}*',
    ],
    lessons: [
      LessonLink('48_gesetze', 31, 'Träume'),
      LessonLink('48_gesetze', 26, 'glauben'),
    ],
  ),
  Technique(
    id: 'anker',
    name: 'Scheinrabatt',
    explain: 'Ein hoher Preis daneben lässt den echten Preis billig wirken. '
        'Oft hat es den hohen Preis nie gegeben.',
    protect: 'Vergleiche mit anderen Händlern, nicht mit dem '
        'durchgestrichenen Preis.',
    answer: 'Was kostet es woanders?',
    patterns: [
      r'statt \d[\d.,]*(?: ?(?:€|euro))?',
      r'(?:uvp|früher|vorher|regulär|normalpreis):? ?\d',
      r'-?\d+ ?% (?:rabatt|reduziert|sparen|günstiger)',
      r'(?:sie sparen|du sparst) \d',
      r'(?:preis|preise) (?:gesenkt|halbiert)',
    ],
    lessons: [LessonLink('verhandeln', 5, 'Anker')],
  ),
];

/// The technique with [id], or null.
Technique? techniqueById(String id) {
  for (final t in techniques) {
    if (t.id == id) return t;
  }
  return null;
}

/// Finds [quote] in [text] (case and spacing ignored) and returns its
/// place. The AI must quote the text; places it cannot show are dropped.
Hit? locateQuote(String text, String quote) {
  final q = quote.trim();
  if (q.length < 3) return null;
  final i = text.toLowerCase().indexOf(q.toLowerCase());
  if (i >= 0) return Hit(i, i + q.length);
  final parts = q.split(RegExp(r'\s+')).map(RegExp.escape).join(r'\s+');
  final m = RegExp(parts, caseSensitive: false, unicode: true).firstMatch(text);
  return m == null ? null : Hit(m.start, m.end);
}

/// Turns the AI answer into findings, keeping only known techniques and
/// quotes that really stand in the text.
List<Finding> aiFindings(String text, List<dynamic> raw) {
  final byId = <String, List<Hit>>{};
  final reasons = <String, String>{};
  for (final r in raw) {
    if (r is! Map) continue;
    final id = r['id'];
    final quote = r['quote'];
    if (id is! String || quote is! String) continue;
    if (techniqueById(id) == null) continue;
    final hit = locateQuote(text, quote);
    if (hit == null) continue;
    final list = byId.putIfAbsent(id, () => []);
    if (!list.any((h) => h.start < hit.end && hit.start < h.end)) {
      list.add(hit);
    }
    final reason = r['reason'];
    if (reason is String && reason.trim().isNotEmpty) {
      reasons.putIfAbsent(id, () => reason.trim());
    }
  }
  return [
    for (final e in byId.entries)
      Finding(techniqueById(e.key)!,
          e.value..sort((a, b) => a.start.compareTo(b.start)),
          fromAi: true, reason: reasons[e.key]),
  ];
}
