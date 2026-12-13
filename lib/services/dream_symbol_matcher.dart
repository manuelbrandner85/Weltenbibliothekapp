import 'package:supabase_flutter/supabase_flutter.dart';

import '../data/spirit_tables.dart';

/// Lower case, umlauts and ß written out, so "Tür" and "Tuer" are equal while
/// "Höhe" and "hohe" stay different.
String _fold(String text) => text
    .toLowerCase()
    .replaceAll('ä', 'ae')
    .replaceAll('ö', 'oe')
    .replaceAll('ü', 'ue')
    .replaceAll('ß', 'ss');

final _word = RegExp('[a-zA-ZäöüÄÖÜß0-9]+');

/// Finds symbols in German text by whole words, never by parts of words.
class DreamWordIndex {
  DreamWordIndex(Map<String, List<String>> keywords)
      : _keys = keywords.keys.toList() {
    keywords.forEach((key, words) {
      for (final raw in words) {
        final kw = _fold(raw).trim();
        if (kw.isEmpty || _ambiguous.contains(kw)) continue;
        final parts = [for (final m in _word.allMatches(kw)) m[0]!];
        if (parts.length > 1) {
          (_phrases[key] ??= []).add(' ${parts.join(' ')} ');
          _add(parts.join(), key);
        } else {
          for (final form in _forms(kw)) {
            _add(form, key);
          }
        }
      }
      for (final form in _extraForms[key]?.split(' ') ?? const <String>[]) {
        _add(form, key);
      }
    });
  }

  final List<String> _keys;
  final _byWord = <String, Set<String>>{};
  final _phrases = <String, List<String>>{};

  void _add(String form, String key) => (_byWord[form] ??= {}).add(key);

  /// Keys found in [text], in the order of the keyword table.
  List<String> match(String text) {
    final cleaned = text
        .replaceAll(_exPartner, ' expartner ')
        .replaceAll(_figureOfSpeech, ' ');
    final found = <String>{};
    final words = <String>[];
    for (final m in _word.allMatches(cleaned)) {
      final original = m[0]!;
      final word = _fold(original);
      words.add(word);
      // "Junge" is a boy, "junge" an adjective; "ahne" is also a verb.
      if (_nounOnly.contains(word) && word[0] == original[0]) continue;
      if (_notASymbol.contains(word)) continue;
      found.addAll(_byWord[word] ?? const {});
      if (_falseStart.hasMatch(word)) continue;
      for (final first in _compoundStarts) {
        if (word.length > first.length + 2 && word.startsWith(first)) {
          found.addAll(_byWord[first] ?? const {});
        }
      }
      final end = _compoundEnd.firstMatch(word);
      if (end != null) found.addAll(_byWord[end[1]!] ?? const {});
    }
    final line = ' ${words.join(' ')} ';
    final folded = _fold(cleaned);
    return [
      for (final key in _keys)
        if (found.contains(key) ||
            (_phrases[key]?.any(line.contains) ?? false) ||
            (_patterns[key]?.hasMatch(folded) ?? false))
          key,
    ];
  }

  /// The word with its German endings and umlaut plurals (Fluss, Flüsse).
  static Set<String> _forms(String kw) {
    if (kw.length < 3) return {kw};
    if (kw.endsWith('e')) {
      final stem = kw.substring(0, kw.length - 1);
      return {
        for (final e in const ['', 'n', 'r', 's', 'm']) '$kw$e',
        for (final e in const ['chen', 'lein']) '${_umlaut(stem) ?? stem}$e',
      };
    }
    final changed = _umlaut(kw);
    return {
      for (final e in const [
        '', 'e', 'en', 'er', 'ern', 'es', 'em', 'n', 's', //
        'in', 'innen', 'chen', 'lein',
      ])
        '$kw$e',
      if (changed != null)
        for (final e in const ['', 'e', 'en', 'er', 'ern', 'n', 'chen', 'lein'])
          '$changed$e',
    };
  }

  /// Last a, o or u changed to its umlaut; null if there is none to change.
  static String? _umlaut(String word) {
    final i = word.lastIndexOf(RegExp('[aou]'));
    if (i < 0) return null;
    // "au" becomes "äu"; "ae", "oe", "ue", "eu" are already umlauts.
    if (word[i] == 'u' && i > 0 && word[i - 1] == 'a') {
      return '${word.substring(0, i)}eu${word.substring(i + 1)}';
    }
    if (i + 1 < word.length && word[i + 1] == 'e') return null;
    if (i > 0 && word[i] == 'u' && word[i - 1] == 'e') return null;
    return '${word.substring(0, i + 1)}e${word.substring(i + 1)}';
  }

  // Keywords with a far more common second meaning.
  static const _ambiguous = {
    'schule', 'bloss', 'rennen', 'hinterher', 'weise', 'weiser', //
    'verlaufen', //
  };

  static const _nounOnly = {
    'junge', 'jungen', 'junger', 'junges', 'jungem', 'ahne', 'ahnen', //
    'kriege', 'kriegen', //
  };

  // Look like a symbol word or a compound of one, but mean something else.
  static const _notASymbol = {
    'abfluss', 'anfeuern', 'durchaus', 'einfluss', 'einfluesse', 'faellen', //
    'grossmutter', 'grossvater', 'herberge', 'herbergen', 'lueften', 'meistern',
    'schlangenlinien', 'schraubenmutter', 'schwiegermutter', 'schwiegervater',
    'toeten', 'ueberfluss', 'ueberpruefung', 'verberge', 'verbergen',
    'warteschlange', 'warteschlangen', 'grabe', 'graben', //
  };

  static const _compoundStarts = [
    'wasser', 'meeres', 'feuer', 'kerzen', 'regen', 'gewitter', 'sturm', //
    'blitz', 'wolken', 'schlangen', 'wolfs', 'adler', 'loewen', 'pferde',
    'fisch', 'eulen', 'raben', 'hunde', 'katzen', 'spinnen', 'schmetterlings',
    'kinder', 'baby', 'treppen', //
  ];

  static final _falseStart = RegExp(
      '^(?:hundert|regener|regenbogen|feuerwerk|feuerzeug|wolkenkratzer|zahn)');

  static final _compoundEnd = RegExp(
      r'^.{2,}?((?:haus|kind|hund|wolf|berg|brand|tuer|stein|boden|feuer|flut|'
      r'meer|fisch|katze|schlange|spinne|treppe|mutter|vater|lehrer|wasser|'
      r'kerze|pferd|flamme|sturm|wolke|fluss|freund|pruefung|haeus|woelf|'
      r'fluess|stuerm|muetter|vaeter|boeden|braend)'
      r'(?:e|en|er|ern|es|n|s|in|innen)?)$');

  static final _exPartner = RegExp(
      r'\bex[\s-]?(?:mann|frau|freund|freundin|partner|partnerin)s?\b',
      caseSensitive: false);

  // "Mir fiel ein, dass ..." is a thought and not a fall, "3 Uhr" no clock.
  static final _figureOfSpeech = RegExp(
      r'\b(?:\d[\d:.]*|\w*(?:eins?|zwei|drei|vier|fünf|sechs|sieben|acht|neun|zehn|elf|zwölf|zwanzig))\s*uhr\b|\b(?:mir|uns) (?:fiel|fällt)\b|\b(?:fiel|fällt) (?:mir|uns)\b',
      caseSensitive: false);

  // Irregular verb forms and everyday words missing in the table.
  static const _extraForms = {
    'wasser': 'see seen teich',
    'regen': 'regnet regnete geregnet dauerregen platzregen nieselregen',
    'feuer': 'brennt brannte brennen brennende brennenden brennendes',
    'wind': 'gegenwind fahrtwind wirbelwind nordwind suedwind',
    'kind': 'jungs',
    'verstorbener': 'verstorben gestorben',
    'ex_partner': 'expartner',
    'fliegen': 'fliege fliegt fliegst flog flogen geflogen schwebe schwebt '
        'schwebte schwebten geschwebt',
    'fallen': 'falle fiel fielen stuerze stuerzte stuerzten gestuerzt '
        'abgestuerzt runtergefallen hinuntergefallen heruntergefallen '
        'hingefallen hinunterfallen',
    'verfolgtwerden': 'verfolgte verfolgten verfolgen verfolger fliehe floh '
        'flohen geflohen fluechte fluechtete fluechten gejagt jagte jagten '
        'jagt weglaufen weggelaufen weggerannt',
    'zu_spaet': 'verpasst verpasse verpasste verpassten verspaetet',
    'verirren': 'verirrt verirrte verirrten verirre labyrinth',
    'pruefung': 'pruefungen',
  };

  static final _patterns = {
    'fallen': RegExp(r'\b(?:bin|war|ist|sind|waren)\b[^.!?]*\bgefallen\b'),
    'verfolgtwerden':
        RegExp(r'\b(?:lief|liefen|laeuft|rannte|rannten|rennt|kam|kamen)\b'
            r'[^.!?]*\bhinterher\b'),
    'verirren': RegExp(r'\bverlief (?:mich|uns)\b|'
        r'\b(?:mich|uns)\b[^.!?]*\b(?:verlief|verlaufen)\b|'
        r'\b(?:finde|fand|finden|fanden) (?:den weg|den ausgang)[^.!?]*\bnicht\b'),
    'auto_unkontrollierbar': RegExp(
        r'\bbremsen?\b[^.!?]*\b(?:versag\w*|nicht|kaputt|defekt)\b|'
        r'\b(?:auto|wagen)\b[^.!?]*\b(?:kontrolle|nicht (?:mehr )?(?:bremsen|anhalten|lenken))\b'),
    'lehrer': RegExp(r'\bweise[rn]? (?:alte[rn]? )?(?:mann|frau)\b'),
  };
}

/// The question a dream symbol asks the dreamer.
String dreamQuestion(String key, String name) =>
    _questions[key] ?? 'Was verbindest du in deinem Alltag mit „$name“?';

const _questions = {
  'tod': 'Was in deinem Leben geht gerade zu Ende?',
  'blut': 'Wofür gibst du gerade sehr viel Kraft?',
  'geld': 'Was ist dir wertvoll und kostet kein Geld?',
  'mond': 'In welcher Phase bist du gerade: im Zunehmen oder im Loslassen?',
  'sonne': 'Was gibt dir Wärme, auch an grauen Tagen?',
  'bruecke': 'Welche zwei Seiten möchtest du verbinden?',
  'zug': 'Wohin fährst du gerade, und hast du das Ziel selbst gewählt?',
  'flugzeug': 'Welcher große Plan hebt gerade ab?',
  'schluessel': 'Welche Tür möchtest du gern öffnen?',
  'hochzeit': 'Wem oder was möchtest du dich ganz versprechen?',
  'baer': 'Wann hast du dich zuletzt richtig ausgeruht?',
  'maus': 'Welche kleine Sache nagt gerade an dir?',
  'toilette': 'Wo fehlt dir im Moment Ruhe für dich allein?',
  'schule': 'Was lernst du gerade, ohne dass es jemand Schule nennt?',
  'telefon': 'Mit wem möchtest du schon lange sprechen?',
  'spiegel': 'Was hast du in deinem Gesicht gesehen?',
  'krieg': 'Welcher Streit in dir braucht ein Gespräch?',
  'haare': 'Wie möchtest du gesehen werden?',
  'kirche': 'Wo findest du Ruhe, wenn es laut wird?',
  'friedhof': 'Von wem oder wovon möchtest du dich in Ruhe verabschieden?',
  'insel': 'Wärst du gerade gern allein, oder bist du es zu oft?',
  'keller': 'Was hast du weggeräumt, ohne es fertig zu machen?',
  'schiff': 'Wohin würdest du gern aufbrechen?',
  'garten': 'Was möchtest du in deinem Leben mehr pflegen?',
  'uhr': 'Wofür hättest du gern mehr Zeit?',
  'brief': 'Welchen Brief würdest du gern schreiben?',
  'maske': 'Vor wem verstellst du dich gerade?',
  'wald': 'Hast du dich im Wald wohlgefühlt oder wolltest du hinaus?',
  'schnee': 'Was darf gerade ruhen?',
  'aufzug': 'Geht dir etwas gerade zu schnell oder zu langsam?',
  'wasser': 'War das Wasser ruhig oder bewegt? Wo fühlst du dich gerade so?',
  'meer': 'Wie hat sich die Weite angefühlt: frei oder verloren?',
  'fluss': 'Was ist in deinem Leben gerade in Bewegung?',
  'regen': 'Was möchtest du gern loslassen oder abwaschen?',
  'feuer': 'Hat dich das Feuer gewärmt oder bedroht? Was brennt dir am Herzen?',
  'kerze': 'Was gibt dir im Moment ein wenig Licht?',
  'erde': 'Was gibt dir gerade festen Boden unter den Füßen?',
  'berg': 'Welche Aufgabe liegt gerade groß vor dir?',
  'stein': 'Was fühlt sich gerade schwer an, und was gibt dir Halt?',
  'luft': 'Wo brauchst du mehr Raum zum Atmen?',
  'wind': 'Woher kommt gerade frischer Wind in dein Leben?',
  'wolke': 'Was siehst du im Moment noch nicht klar?',
  'blitz': 'Was hat dich zuletzt überrascht?',
  'schlange': 'Was verändert sich gerade bei dir?',
  'wolf': 'Zu wem gehörst du, und wo gehst du lieber allein?',
  'adler': 'Was siehst du klarer, wenn du Abstand nimmst?',
  'loewe': 'Wo möchtest du mutiger auftreten?',
  'pferd': 'Wohin zieht es dich gerade mit ganzer Kraft?',
  'fisch': 'Welches Gefühl ist bisher unter der Oberfläche geblieben?',
  'eule': 'Was weißt du schon, obwohl es niemand ausgesprochen hat?',
  'rabe': 'Welche Nachricht oder Antwort erwartest du?',
  'hund': 'Auf wen kannst du dich verlassen?',
  'katze': 'Wo möchtest du mehr nach deinem eigenen Kopf leben?',
  'spinne':
      'Woran hast du lange gearbeitet, oder wo fühlst du dich verstrickt?',
  'schmetterling': 'Was an dir hat sich im letzten Jahr verändert?',
  'mutter': 'Was hättest du ihr im Traum gern gesagt?',
  'vater': 'Was hättest du ihm im Traum gern gesagt?',
  'kind': 'Was hat dir als Kind Freude gemacht und fehlt dir heute?',
  'baby': 'Was ist in deinem Leben noch ganz neu und braucht Schutz?',
  'verstorbener': 'Woran erinnert dich dieser Mensch am liebsten?',
  'fremder':
      'Welche Eigenschaft hatte die fremde Person? Kennst du sie von dir?',
  'geliebter': 'Was wünschst du dir gerade von Nähe?',
  'ex_partner': 'Was hast du aus dieser Zeit gelernt?',
  'freund': 'Bei wem möchtest du dich mal wieder melden?',
  'lehrer': 'Welchen Rat würdest du dir heute selbst geben?',
  'doppelgaenger': 'Was hat die andere Person getan, das du dich nicht traust?',
  'schatten_person': 'Was möchtest du gerade lieber nicht anschauen?',
  'fliegen': 'Wo fühlst du dich gerade frei, oder wo wärst du es gern?',
  'fallen':
      'Wo hast du das Gefühl, den Halt zu verlieren? Wer kann dich stützen?',
  'verfolgtwerden': 'Welcher Sache gehst du gerade aus dem Weg?',
  'nackt': 'Wo hast du Sorge, dass andere zu viel von dir sehen?',
  'zaehne_verlieren': 'Wo fühlst du dich im Moment unsicher?',
  'auto_unkontrollierbar': 'Was läuft gerade schneller, als dir lieb ist?',
  'pruefung': 'Wo hast du das Gefühl, dich beweisen zu müssen?',
  'zu_spaet': 'Was setzt dich gerade unter Zeitdruck?',
  'schwanger': 'Welche Idee wächst gerade in dir heran?',
  'verirren': 'Bei welcher Entscheidung fehlt dir noch die Richtung?',
  'haus': 'In welchem Raum warst du, und wie hast du dich dort gefühlt?',
  'tuer': 'War die Tür offen oder zu? Was könnte dahinter sein?',
  'treppe': 'Ging es hinauf oder hinab? Was passt davon zu deinem Alltag?',
};

/// The dream symbols with their word index. The built-in table works at once,
/// [preload] replaces it with the server's copy.
class DreamSymbolMatcher {
  DreamSymbolMatcher._() {
    _use(spiritTableFallback('dream_symbols'));
  }
  static final DreamSymbolMatcher instance = DreamSymbolMatcher._();

  late DreamWordIndex _index;
  Map<String, Map<String, dynamic>> _symbols = {};
  bool _loaded = false;

  void _use(List<Map<String, dynamic>> rows) {
    _symbols = {for (final r in rows) r['symbol_key'] as String: r};
    _index = DreamWordIndex({
      for (final r in rows)
        r['symbol_key'] as String: [
          for (final k in (r['keywords'] as List?) ?? const []) '$k',
        ],
    });
  }

  Future<void> preload() async {
    if (_loaded) return;
    _loaded = true;
    _use(await loadSpiritTable(
      'dream_symbols',
      () async => await Supabase.instance.client
          .from('dream_symbols')
          .select('symbol_key, symbol_name, emoji, keywords, meanings')
          .order('sort_order'),
    ));
  }

  List<String> match(String text) => _index.match(text);

  /// All symbols in lexicon order.
  List<Map<String, dynamic>> get symbols => _symbols.values.toList();

  Map<String, dynamic>? symbol(String key) => _symbols[key];

  String nameOf(String key) => _symbols[key]?['symbol_name'] as String? ?? key;
}
