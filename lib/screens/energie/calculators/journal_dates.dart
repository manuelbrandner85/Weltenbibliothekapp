import '../../../services/storage_service.dart';

/// Zeitpunkte aller Einträge, die die Person auf diesem Gerät selbst
/// geschrieben hat (Spirit-, Mond-, Chakra-, Numerologie- und
/// Gematria-Tagebuch).
Future<List<DateTime>> loadJournalDates() async {
  const boxes = [
    'journal_entries',
    'moon_journal',
    'chakra_journal',
    'numerology_journal',
    'gematria_journal',
  ];
  final dates = <DateTime>[];
  for (final name in boxes) {
    final box = await StorageService().getBox(name);
    for (final entry in box.values) {
      if (entry is! Map) continue;
      final raw = entry['timestamp'] ?? entry['date'];
      final date = raw is int
          ? DateTime.fromMillisecondsSinceEpoch(raw)
          : DateTime.tryParse('$raw');
      if (date != null) dates.add(date);
    }
  }
  return dates;
}
