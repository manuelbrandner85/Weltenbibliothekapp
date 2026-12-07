// The mantra of the day, the same on every page. Works without internet.

import '../data/mantras_extended.dart';

MantraEntry mantraOfTheDay([DateTime? at]) {
  final now = at ?? DateTime.now();
  final day = DateTime.utc(now.year, now.month, now.day)
      .difference(DateTime.utc(2024))
      .inDays;
  return mantraLibrary[day % mantraLibrary.length];
}
