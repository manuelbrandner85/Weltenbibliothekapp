import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/data/hermetic_laws.dart';
import 'package:weltenbibliothek/data/moon_phase_advice.dart';
import 'package:weltenbibliothek/data/sephira_texts.dart';
import 'package:weltenbibliothek/data/symbol_themes.dart';
import 'package:weltenbibliothek/services/ancestor_tree.dart';
import 'package:weltenbibliothek/services/crystal_match.dart';
import 'package:weltenbibliothek/services/moon_calculator.dart';
import 'package:weltenbibliothek/services/moon_journal_migration.dart';
import 'package:weltenbibliothek/services/spirit_calculations/kabbalah_engine.dart';
import 'package:weltenbibliothek/services/spirit_store.dart';

class _Server implements SpiritRemote {
  final sent = <Map<String, dynamic>>[];

  @override
  String? get userId => 'u1';

  @override
  Future<List<Map<String, dynamic>>> fetch(String t, String userId) async => [];

  @override
  Future<void> insert(String t, Map<String, dynamic> row) async =>
      sent.add(row);

  @override
  Future<void> update(String t, Map<String, dynamic> row) async =>
      sent.add(row);

  @override
  Future<void> delete(String t, String id) async {}
}

class _Box implements SpiritBox {
  final _data = <String, String>{};

  @override
  dynamic read(String table) =>
      _data[table] == null ? null : jsonDecode(_data[table]!);

  @override
  Future<void> write(String table, dynamic value) async =>
      _data[table] = jsonEncode(value);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  CrystalGoal goal(String name) =>
      crystalGoals.firstWhere((g) => g.name == name);

  group('Kristalle', () {
    test('every goal has stones with a reason, and partners', () {
      for (final g in crystalGoals) {
        final ranked = rankCrystals(g);
        expect(ranked.length, greaterThan(3), reason: g.name);
        for (final c in ranked) {
          expect(crystalReasons(c, g), isNotEmpty);
        }
        final stone = ranked.first;
        final partners = crystalPartners(stone, g);
        expect(partners, isNotEmpty);
        expect(partners, isNot(contains(stone)));
      }
    });

    test('"Mut" does not match "Mutter-Erde"', () {
      expect(
          crystalReasons(findCrystal('Lepidocrocit')!, goal('Mut')), isEmpty);
      expect(crystalReasons(findCrystal('Amazonit')!, goal('Mut')),
          ['Mut-zur-Wahrheit']);
    });

    test('chakra and element move a stone up, only own stones are offered', () {
      expect(rankCrystals(goal('Schutz'), chakra: 'Hals').first.name, 'Türkis');
      final own = [findCrystal('Fluorit')!, findCrystal('Rubin')!];
      expect(
          rankCrystals(goal('Mut'), from: own).map((c) => c.name), ['Rubin']);
      expect(rankCrystals(goal('Schutz'), from: own), isEmpty);
    });

    test('finds a stone in any spelling', () {
      const names = {
        'Lapislazuli': 'Lapis Lazuli',
        'Grüner Aventurin': 'Aventurin',
        'Tuerkis': 'Türkis',
        'Carneol': 'Karneol',
        'Rose Quartz': 'Rosenquarz',
        'Amethystdruse': 'Amethyst',
        'ein schwarzer Turmalin': 'Schwarzer Turmalin',
        'Quarz (Bergkristall)': 'Bergkristall',
        'Roter Jaspis': 'Jaspis (Roter)',
        'Achroit': 'Achroit (Weißer Turmalin)',
      };
      names.forEach((text, name) => expect(findCrystal(text)?.name, name));
      expect(findCrystal('Opalith'), isNull);
      expect(findCrystal('Unbekannt'), isNull);
      expect(findCrystal(''), isNull);
      for (final c in crystals) {
        expect(findCrystal(c.name), c, reason: c.name);
      }
    });
  });

  group('Hermetik', () {
    String best(String text, [Map<int, int> answers = const {}]) =>
        matchHermeticLaws(text, answers).first.number;

    test('the words of the situation choose the law', () {
      expect(best('Ich grüble und mache mir Sorgen'), 'I');
      expect(best('Schon wieder dasselbe wie früher'), 'II');
      expect(best('Ich habe Streit und viel Wut'), 'IV');
      expect(best('Seit der Trennung bin ich traurig'), 'V');
      expect(best('Schulden und Ärger im Job'), 'VI');
      expect(matchHermeticLaws('Meine Mutter', const {}), isEmpty);
    });

    test('without known words the answers decide', () {
      expect(best('Hallo', {4: 3, 0: 1}), 'V');
      expect(best('Hallo', {2: 0, 5: 1}), 'III');
    });

    test('knows the part of life and when real help is needed', () {
      expect(hermeticArea('Mein Chef und das Geld'), 'bei Arbeit und Geld');
      expect(hermeticArea('Ich wäre lieber woanders'), 'in deiner Lage');
      expect(needsRealHelp('Ich will nicht mehr leben'), isTrue);
      expect(needsRealHelp('Er schlägt mich'), isTrue);
      expect(needsRealHelp('Sie hat etwas vorgeschlagen'), isFalse);
      expect(needsRealHelp('Das macht mir das Leben schwer'), isFalse);
    });

    test('seven days bring seven laws', () {
      expect({
        for (var d = 1; d < 8; d++) hermeticLawOfTheDay(DateTime(2026, 3, d)),
      }, hasLength(7));
      for (final l in hermeticLaws) {
        expect(
            l.taskFor('hier'), allOf(contains('hier'), isNot(contains('{'))));
      }
    });
  });

  test('every life path has its Sephira text and a path', () {
    for (var n = 1; n < 10; n++) {
      final name = KabbalahEngine.calculatePersonalSephira(n)['name'] as String;
      final own = sephiraTexts[n - 1].name;
      // The sixth one is spelled differently in the two sources.
      expect(own.substring(0, 3), name.substring(0, 3));
      expect(kabbalahPathOfTheDay(own, DateTime(2026, 12, n)).subtitle,
          contains(own));
    }
  });

  test('every moon phase has advice', () {
    expect(moonPhaseAdvice.keys.toSet(), moonPhaseLabels.keys.toSet());
  });

  test('every sign of a theme can be drawn', () {
    for (final t in symbolThemes) {
      expect(symbolDrawing.keys, containsAll(t.signs));
    }
  });

  group('Ahnen', () {
    test('the old tree is carried over once and stays on the device', () async {
      final old = jsonEncode({
        'mother': {
          'name': 'Anna',
          'profession': 'Köchin',
          'theme': 'Mut, Fleiß'
        },
        'mgrandma': {'name': '', 'theme': 'Sparsamkeit'},
        'father': {'name': '', 'theme': ''},
      });
      SharedPreferences.setMockInitialValues({'family_tree_v1': old});
      final server = _Server();
      final store = SpiritStore('ancestors', remote: server, box: _Box());
      await migrateFamilyTree(store);
      await migrateFamilyTree(store);
      final prefs = await SharedPreferences.getInstance();
      // A lost flag must not double the people either.
      await prefs.remove('family_tree_v1_migrated');
      await migrateFamilyTree(store);

      final rows = {for (final r in await store.rows()) r['relation']: r};
      expect(await store.rows(), hasLength(2));
      expect(rows['mother']!['name'], 'Anna');
      expect(rows['mother']!['known_traits'], ['Mut', 'Fleiß']);
      expect(rows['mother']!['story'], 'Beruf: Köchin');
      expect(rows['grandmother_mat']!['name'], 'Großmutter');
      expect(server.sent, isEmpty);
      expect(prefs.getString('family_tree_v1'), old);
    });

    test('a theme counts when two generations share it', () {
      final rows = [
        {
          'relation': 'mother',
          'known_traits': ['sparsam', 'Humor']
        },
        {
          'relation': 'father',
          'known_traits': ['Humor']
        },
        {'relation': 'grandfather_pat', 'healing_needed': 'große Sparsamkeit'},
        {'relation': 'other', 'gifts': 'Humor'},
      ];
      expect(repeatedThemes(rows), {'sparsa': 'sparsam'});
    });
  });

  test('old moon entries are copied once', () async {
    final server = _Server();
    final store = SpiritStore('moon_journal', remote: server, box: _Box());
    final entries = [
      {
        'date_iso': '2025-03-14T21:05:00.000',
        'note': 'Ruhige Nacht',
        'mood': 'Klar',
        'moon_phase_name': 'Vollmond',
      },
    ];
    await copyMoonEntries(entries, store);
    await copyMoonEntries(entries, store);
    final row = (await store.rows()).single;
    expect(row['entry_date'], '2025-03-14');
    expect(row['moon_phase'], 'full_moon');
    expect(row['content'], 'Ruhige Nacht\nStimmung: Klar');
    expect(server.sent, isEmpty);
  });
}
