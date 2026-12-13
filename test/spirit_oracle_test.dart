import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/data/deity_questions.dart';
import 'package:weltenbibliothek/data/elder_futhark_24.dart';
import 'package:weltenbibliothek/data/rune_sentences.dart';
import 'package:weltenbibliothek/data/tarot_sentences.dart';
import 'package:weltenbibliothek/screens/energie/energie_recherche_screen.dart';
import 'package:weltenbibliothek/services/dream_patterns.dart';
import 'package:weltenbibliothek/services/dream_symbol_matcher.dart';
import 'package:weltenbibliothek/services/spirit_day.dart';

void main() {
  final matcher = DreamSymbolMatcher.instance;

  const dreams = <String, List<String>>{
    'Ich habe heute ein Eis gegessen und war bei Butter und Brot.': [],
    'Ich bin über die Häuser geflogen und dann ins Meer gestürzt.': [
      'meer',
      'fliegen',
      'fallen',
      'haus'
    ],
    'Zwei Wölfe liefen mir hinterher, ich floh durch die Haustür.': [
      'wolf',
      'verfolgtwerden',
      'tuer'
    ],
    'Mir sind alle Zähne ausgefallen.': ['zaehne_verlieren'],
    'Mein Exfreund stand im Regen auf der Treppe.': [
      'regen',
      'ex_partner',
      'treppe'
    ],
    'Ich war mit meinem Ex-Freund am Fluss.': ['fluss', 'ex_partner'],
    'Hunderte Leute standen unter dem Regenbogen, es war bloß ein Windelwitz.':
        [],
    'Mir fiel ein, dass ich den Zug verpasst habe.': ['zu_spaet', 'zug'],
    'Ich bin in ein tiefes Loch gefallen.': ['fallen'],
    'Das Geschenk hat mir gut gefallen.': [],
    'Der Junge spielte mit einem Schäferhund.': ['hund', 'kind'],
    'Eine junge Frau ahnte nichts, ich werde verschwinden und mich verbergen.':
        [],
    'Die Bremsen am Auto haben nicht funktioniert.': ['auto_unkontrollierbar'],
    'Auf diese Weise ist alles durchaus gut verlaufen.': [],
    'Ein weiser alter Mann gab mir eine Kerze.': ['kerze', 'lehrer'],
    'Die Fluesse waren voller Goldfische und Wasserschlangen.': [
      'wasser',
      'fluss',
      'schlange',
      'fisch'
    ],
    'In der Pruefung war ich nackt.': ['nackt', 'pruefung'],
    'Ich kam zu spät zur Schule.': ['zu_spaet', 'schule'],
    'Das Kätzchen und die Hündin schliefen auf hohen Bergen.': [
      'berg',
      'hund',
      'katze'
    ],
    'Ich will nächste Woche meinen Einfluss überprüfen und die Steuer regeln.':
        [],
    'Meine verstorbene Mutter hat gelacht.': ['mutter', 'verstorbener'],
    'Ich habe mich im Wald verlaufen.': ['verirren', 'wald'],
    'Um drei Uhr kriege ich Hunger, wir graben ein Loch.': [],
    'Der Bär lag im Schnee vor der Brücke.': ['baer', 'schnee', 'bruecke'],
    'Ich suchte den Schlüssel zum Keller.': ['schluessel', 'keller'],
    'Um 3:30 Uhr wachte ich auf, mir fiel nichts ein.': [],
  };
  dreams.forEach((text, keys) {
    test('dream: $text', () {
      expect(matcher.match(text), unorderedEquals(keys));
    });
  });

  test('every dream symbol has its own question', () {
    final questions = {
      for (final s in matcher.symbols)
        dreamQuestion(s['symbol_key'] as String, ''),
    };
    expect(questions, hasLength(matcher.symbols.length));
  });

  test('dream patterns count symbols, moods and lucid dreams', () {
    final patterns = DreamPatterns([
      {
        'symbol_tags': ['meer', 'haus'],
        'mood': 'angst',
        'dream_date': '2026-12-07',
        'lucid': true,
      },
      {
        'symbol_tags': ['meer'],
        'mood': 'angst',
        'dream_date': '2026-11-30',
      },
      {'symbol_tags': null, 'mood': 'freude', 'dream_date': '2026-12-01'},
    ]);
    expect(patterns.symbols, {'meer': 2, 'haus': 1});
    expect(patterns.mainSymbol, 'meer');
    expect(patterns.mainMood, 'angst');
    expect(patterns.weekdays['Montag'], 2);
    expect(patterns.lucid, 1);
    final text = patterns.sentences(matcher.nameOf).join(' ');
    expect(text, contains('3 Träume'));
    expect(text, contains('(2 Mal)'));
  });

  test('all 78 tarot cards speak in sentences', () {
    expect(tarotDeck, hasLength(78));
    for (final card in tarotDeck) {
      for (final reversed in [false, true]) {
        expect(card.sentence(reversed: reversed), endsWith('.'));
      }
    }
  });

  test('every rune has a text and a step', () {
    for (final lesson in elderFutharkPath24) {
      final texts = runeSentences[lesson.title.split(' ').last];
      expect(texts?[0], isNotNull, reason: lesson.title);
      expect(texts?[2], isNotNull, reason: lesson.title);
    }
  });

  test('every deity has a question and a task', () {
    expect(deityQuestions, hasLength(42));
    for (final texts in deityQuestions.values) {
      expect(texts, hasLength(2));
      expect(texts[0], endsWith('?'));
    }
    expect(deityQuestions.keys, containsAll(goddesses));
    expect(deityQuestions, contains(deityName('Athena')));
    expect(deityQuestions, contains(deityName('Freyja')));
  });

  test('a search finds the built-in topic', () {
    expect(spiritTopic('Chakra öffnen'), 'chakren');
    expect(spiritTopic(' Tarot '), 'tarot');
    expect(spiritTopic('Human Design'), 'human design');
    expect(spiritTopic('a'), isNull);
    expect(spiritTopic('Humanismus'), isNull);
  });
}
