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
int verdictSide(String verdict) => _side(verdict) ?? 0;

/// Null when the wording says nothing we know.
int? _side(String verdict) {
  // "Größtenteils falsch" leans to one side, "teilweise falsch" does not.
  final v = verdict.toLowerCase().replaceAll('größtenteils', '');
  bool has(String pattern) => RegExp(pattern).hasMatch(v);
  if (has('teil|halb|umstritten|kontext|nicht verifiziert|nicht bewiesen|'
      'unbewiesen|'
      'mixture|half|partly|unproven|unbelegt|veraltet')) {
    return 0;
  }
  if (has('falsch|unwahr|irref|kein beleg|nicht belegt|nicht glaubw|fake|'
      'false|misleading|satire|unzutreffend|erfunden|manipul|'
      'übertrieben|nicht richtig|stimmt nicht')) {
    return -1;
  }
  return has('wahr|richtig|korrekt|zutreffend|true|correct|stimmt') ? 1 : null;
}

/// Health dangers and hate against groups: here the checkers' own clear word
/// stays, a neutral label would hide a warning.
final _klareWarnung = RegExp(
    r'krebs|tumor|impf|heil|bleich|chlordioxid|\bmms\b|medikament|arznei|'
    r'virus|viren|corona|covid|\baids\b|\bhiv\b|gift|vergift|krank|therapie|'
    r'diabetes|insulin|masern|autis|schwanger|cancer|vaccin|cure|'
    r'\bjude|jüd|holocaust|zionis|protokolle|rothschild|auschwitz|'
    r'\bjews?\b|jewish|muslim|flüchtling|migrant',
    caseSensitive: false);

bool brauchtKlareWarnung(String claim) => _klareWarnung.hasMatch(claim);

final _faelschung = RegExp(
    r'(^|[^a-zäöüß])(fälschung|gefälscht|forged|forgery)',
    caseSensitive: false);

/// Neutral wording for a verdict. The verdict itself is never changed, see
/// [quellenlageZeile], which also quotes it.
String verdictLabel(String verdict, {String claim = ''}) {
  if (_faelschung.hasMatch(verdict)) return 'Nachgewiesene Fälschung';
  if (verdict.toLowerCase().contains('satire')) return 'Satire';
  final side = _side(verdict);
  if (side == null || (side < 1 && brauchtKlareWarnung(claim))) return verdict;
  return switch (side) {
    1 => 'Bestätigt',
    -1 => 'Offiziell bestritten',
    _ => 'Mehrere Versionen',
  };
}

/// Neutral label plus who says it, in the checker's own words.
String quellenlageZeile(String publisher, String verdict, {String claim = ''}) {
  final wer = publisher.isEmpty ? 'Die Prüfung' : publisher;
  if (verdict.isEmpty) return 'Geprüft von $wer';
  final label = verdictLabel(verdict, claim: claim);
  return label == verdict
      ? 'Geprüft von $wer: $verdict'
      : '$label. $wer schreibt: „$verdict“';
}

/// Throws when the search itself fails.
Future<ClaimCheck> checkClaim(String input) async {
  final words = claimWords(input);
  if (words.isEmpty) return ClaimCheck(input, const [], const [], const []);
  final all = await OsintApis.instance.fetchFactChecks(words);
  if (all is KbResult<FactCheck> && all.failed) {
    throw Exception('Prüfungen nicht erreichbar');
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
