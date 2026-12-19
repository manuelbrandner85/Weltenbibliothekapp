// The one index of the app for the knowledge rooms, built on first use.

import '../../services/app_suche/app_suche_quellen.dart';
import '../../services/wissensraum/welten_index.dart';

WeltenIndex? _index;

/// Index over every local entry of the app search.
WeltenIndex weltenIndex() => _index ??= WeltenIndex.aus(appSuche);

/// Builds the index after the first frame, so the page can show a calm
/// "loading" line instead of freezing.
Future<WeltenIndex> weltenIndexSpaeter() async {
  if (_index != null) return _index!;
  await Future<void>.delayed(const Duration(milliseconds: 60));
  return weltenIndex();
}
