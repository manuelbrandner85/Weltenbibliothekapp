// Own encounters with guides, kept on this phone only.

import 'fruehere_leben_ablage.dart';

const geistfuehrerAblage =
    Ablage<ReiseNotiz>('geistfuehrer_begegnungen_v1', ReiseNotiz.fromJson);

/// Guides that came more than once, most frequent first. The name counts
/// without capitals and outer spaces; the newest spelling is shown.
List<MapEntry<String, int>> wiederkehrende(List<ReiseNotiz> notizen) {
  final sortiert = [...notizen]..sort((a, b) => b.am.compareTo(a.am));
  final namen = <String, String>{};
  final zahl = <String, int>{};
  for (final n in sortiert) {
    final name = n.feld('name').trim();
    if (name.isEmpty) continue;
    final key = name.toLowerCase();
    namen.putIfAbsent(key, () => name);
    zahl[key] = (zahl[key] ?? 0) + 1;
  }
  return [
    for (final e in zahl.entries)
      if (e.value > 1) MapEntry(namen[e.key]!, e.value),
  ]..sort((a, b) => b.value.compareTo(a.value));
}
