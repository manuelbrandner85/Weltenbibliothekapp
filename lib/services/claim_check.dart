// "Stimmt das?": published fact checks for a claim, sorted by their verdict.

import '../screens/materie/kaninchenbau/models/thread.dart';
import '../screens/materie/kaninchenbau/services/kb_result.dart';
import '../screens/materie/kaninchenbau/services/osint_apis.dart';

class ClaimCheck {
  const ClaimCheck(this.claim, this.pro, this.contra, this.open);

  final String claim;
  final List<FactCheck> pro;
  final List<FactCheck> contra;
  final List<FactCheck> open;

  bool get empty => pro.isEmpty && contra.isEmpty && open.isEmpty;
}

/// Words to search for. A link becomes the words of its address.
String claimWords(String input) {
  final text = input.trim();
  final uri = Uri.tryParse(text);
  if (uri == null || !uri.hasScheme || uri.host.isEmpty) return text;
  final parts = uri.pathSegments.where((s) => s.contains('-')).toList()
    ..sort((a, b) => b.length.compareTo(a.length));
  if (parts.isEmpty) return '';
  return parts.first
      .replaceAll(RegExp(r'\.\w+$'), '')
      .split(RegExp(r'[-_]+'))
      .where((w) => !RegExp(r'^\d*$').hasMatch(w))
      .join(' ');
}

/// 1 supports the claim, -1 speaks against it, 0 is undecided.
int verdictSide(String verdict) {
  final v = verdict.toLowerCase();
  bool has(String pattern) => RegExp(pattern).hasMatch(v);
  if (has('teil|halb|umstritten|kontext|nicht verifiziert|nicht bewiesen|'
      'mixture|half|partly|unproven|unbelegt|veraltet')) {
    return 0;
  }
  if (has('falsch|unwahr|irref|kein beleg|nicht belegt|nicht glaubw|fake|'
      'false|misleading|satire|unzutreffend|erfunden|manipul|'
      'übertrieben|nicht richtig|stimmt nicht')) {
    return -1;
  }
  return has('wahr|richtig|korrekt|zutreffend|true|correct|stimmt') ? 1 : 0;
}

/// Throws when the search itself fails.
Future<ClaimCheck> checkClaim(String input) async {
  final words = claimWords(input);
  if (words.isEmpty) return ClaimCheck(input, const [], const [], const []);
  final all = await OsintApis.instance.fetchFactChecks(words);
  if (all is KbResult<FactCheck> && all.failed) {
    throw Exception('Faktenchecks nicht erreichbar');
  }
  // Automatic estimates have no source and are left out.
  final found = all
      .where((c) => (c.url ?? '').startsWith('http') && c.verdict.isNotEmpty)
      .take(8)
      .toList();
  List<FactCheck> side(int s) => [
        for (final c in found)
          if (verdictSide(c.verdict) == s) c
      ];
  return ClaimCheck(words, side(1), side(-1), side(0));
}
