/// Pure input helpers for the profile editor (kept separate for unit tests).
library;

/// Parses a German date `TT.MM.JJJJ` strictly.
///
/// Returns `null` for malformed input and for impossible dates such as
/// `31.02.1990` or `15.13.1990`, which `DateTime` would otherwise silently
/// roll over into the next month or year.
DateTime? parseGermanDate(String value) {
  final match = RegExp(r'^(\d{2})\.(\d{2})\.(\d{4})$').firstMatch(value.trim());
  if (match == null) return null;
  final day = int.parse(match.group(1)!);
  final month = int.parse(match.group(2)!);
  final year = int.parse(match.group(3)!);
  if (month < 1 || month > 12 || day < 1) return null;
  final date = DateTime(year, month, day);
  if (date.year != year || date.month != month || date.day != day) {
    return null;
  }
  return date;
}

/// Parses a time of birth such as `14:30`, `9:05`, `14.30` or `14:30:00`.
///
/// Returns it as `HH:mm`, or `null` when it is no time of day.
String? parseBirthTime(String value) {
  final match = RegExp(r'^(\d{1,2})[:.](\d{2})(?:[:.]\d{2}(?:\.\d+)?)?$')
      .firstMatch(value.trim());
  if (match == null) return null;
  final hour = int.parse(match.group(1)!);
  final minute = int.parse(match.group(2)!);
  if (hour > 23 || minute > 59) return null;
  return '${hour.toString().padLeft(2, '0')}:'
      '${minute.toString().padLeft(2, '0')}';
}

/// Returns [url] only when it is a remote http(s) URL.
///
/// Local file paths (e.g. a picked image whose upload failed) must never be
/// stored or synced as the avatar URL.
String? remoteAvatarUrlOrNull(String? url) {
  if (url == null) return null;
  final trimmed = url.trim();
  if (trimmed.startsWith('https://') || trimmed.startsWith('http://')) {
    return trimmed;
  }
  return null;
}
