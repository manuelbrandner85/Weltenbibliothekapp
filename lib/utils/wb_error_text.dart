/// Turns an exception into a short German hint. Raw exception texts never
/// belong on screen.
String wbErrorText(Object? error) {
  final text = error.toString().toLowerCase();
  bool has(List<String> parts) => parts.any(text.contains);

  if (has(const [
    'socketexception',
    'failed host lookup',
    'clientexception',
    'xmlhttprequest',
    'failed to fetch',
    'network is unreachable',
    'connection refused',
    'connection closed',
  ])) {
    return 'Keine Verbindung zum Server. Bitte prüfe dein Internet.';
  }
  if (has(const ['für dich gesperrt'])) {
    return 'Dieser Bereich ist gerade für dich gesperrt.';
  }
  if (has(const ['timeout', 'timed out'])) {
    return 'Der Server antwortet gerade nicht. Bitte versuche es gleich noch einmal.';
  }
  if (has(const ['rate-limit', 'rate limit', '(429)'])) {
    return 'Gerade zu viele Anfragen. Bitte warte einen Moment.';
  }
  if (has(const ['permission', 'access_denied', 'access denied'])) {
    return 'Der Zugriff wurde nicht erlaubt.';
  }
  return 'Bitte versuche es noch einmal.';
}
