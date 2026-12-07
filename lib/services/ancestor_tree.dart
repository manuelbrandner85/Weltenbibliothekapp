// People of the family tree: carries over the old Stammbaum and finds themes
// that come back over the generations.

import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'spirit_store.dart';

const _oldTree = 'family_tree_v1';
const _done = 'family_tree_v1_migrated';

/// Slot of the old tree: relation and the name for someone without one.
const _slots = {
  'self': ('self', 'Ich'),
  'mother': ('mother', 'Mutter'),
  'father': ('father', 'Vater'),
  'mgrandma': ('grandmother_mat', 'Großmutter'),
  'mgrandpa': ('grandfather_mat', 'Großvater'),
  'fgrandma': ('grandmother_pat', 'Großmutter'),
  'fgrandpa': ('grandfather_pat', 'Großvater'),
};

Future<void>? _running;

/// Copies the old tree into [store] once. The old entries stay untouched, and
/// as promised back then the people never leave the device.
Future<void> migrateFamilyTree([SpiritStore? store]) =>
    _running ??= _migrate(store ?? SpiritStore.of('ancestors'))
        .whenComplete(() => _running = null);

Future<void> _migrate(SpiritStore store) async {
  final prefs = await SharedPreferences.getInstance();
  final raw = prefs.getString(_oldTree);
  if (raw == null || prefs.getBool(_done) == true) return;
  final Map<String, dynamic> old;
  try {
    old = jsonDecode(raw) as Map<String, dynamic>;
  } catch (_) {
    return;
  }
  final there = {for (final r in await store.rows()) r['tree_slot']};
  for (final slot in _slots.entries) {
    final m = old[slot.key];
    if (m is! Map || there.contains(slot.key)) continue;
    String text(String key) => '${m[key] ?? ''}'.trim();
    final job = text('profession');
    final story = [
      if (job.isNotEmpty) 'Beruf: $job',
      if (text('notes').isNotEmpty) text('notes'),
    ].join('\n');
    if ('${text('name')}${text('theme')}$story'.isEmpty) continue;
    await store.insert({
      'tree_slot': slot.key,
      'relation': slot.value.$1,
      'name': text('name').isEmpty ? slot.value.$2 : text('name'),
      'known_traits': [
        for (final t in text('theme').split(','))
          if (t.trim().isNotEmpty) t.trim(),
      ],
      'story': story.isEmpty ? null : story,
    }, onlyHere: true);
  }
  await prefs.setBool(_done, true);
}

/// 0 for the user, 1 for the parents, and so on; null when unknown.
int? ancestorGeneration(Object? relation) => const {
      'self': 0,
      'sibling': 0,
      'mother': 1,
      'father': 1,
      'aunt': 1,
      'uncle': 1,
      'grandmother_mat': 2,
      'grandfather_mat': 2,
      'grandmother_pat': 2,
      'grandfather_pat': 2,
      'great_grandmother': 3,
      'great_grandfather': 3,
    }[relation];

const _fillers = {
  'alles', 'andere', 'anderen', 'dabei', 'damit', 'durch', 'einen', 'einem', //
  'einer', 'eines', 'etwas', 'familie', 'gegen', 'große', 'großer', 'haben',
  'hatte', 'hatten', 'immer', 'ihren', 'ihrer', 'jahre', 'jahren', 'keine',
  'keinen', 'konnte', 'leben', 'manchmal', 'meine', 'meiner', 'musste',
  'mutter', 'nicht', 'nichts', 'seine', 'seinen', 'seiner', 'später', 'starke',
  'unter', 'vater', 'viele', 'vielen', 'waren', 'wegen', 'weniger', 'werden',
  'wollte', 'worden', 'wurde', 'wurden',
};

/// Words of one person that can be a theme: key to the word as written.
Map<String, String> ancestorWords(Map<String, dynamic> row) {
  final text = [
    ...(row['known_traits'] as List? ?? const []),
    row['healing_needed'] ?? '',
    row['gifts'] ?? '',
  ].join(' ');
  final words = <String, String>{};
  for (final w in text.split(RegExp('[^A-Za-zÄÖÜäöüß]+'))) {
    final key = w.toLowerCase();
    if (key.length < 5 || _fillers.contains(key)) continue;
    // "Sparsam" and "Sparsamkeit" are the same theme.
    words.putIfAbsent(key.length > 6 ? key.substring(0, 6) : key, () => w);
  }
  return words;
}

/// Themes of at least two generations: key to the word.
Map<String, String> repeatedThemes(List<Map<String, dynamic>> rows) {
  final generations = <String, Set<int>>{};
  final names = <String, String>{};
  for (final r in rows) {
    final generation = ancestorGeneration(r['relation']);
    if (generation == null) continue;
    ancestorWords(r).forEach((key, word) {
      generations.putIfAbsent(key, () => {}).add(generation);
      names.putIfAbsent(key, () => word);
    });
  }
  return {
    for (final e in generations.entries)
      if (e.value.length > 1) e.key: names[e.key]!,
  };
}
