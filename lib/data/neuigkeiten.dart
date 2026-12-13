// What is new, written for readers: one entry per update, newest first.
//
// The newest entry is shown once after the update has been installed, and
// the patch workflow sends it along with the "Update bereit" note
// (tools/updates/news_line.py reads the JSON below). Write it plainly:
// what it is, where to find it. No technical words.

import 'dart:convert';

const neuigkeitenJson = r'''
{
  "updates": [
    {
      "id": "2026-12-13",
      "titel": "Raunächte, Akten, eine Suche für alles und ganze Bücher",
      "items": [
        {
          "titel": "Raunächte und Jahresfeste",
          "was": "Für jede der zwölf Nächte: was man früher tat, ein Gedanke, eine Übung und dein Traumtagebuch, das nur auf deinem Handy liegt. Auf Wunsch erinnert dich die App jeden Abend.",
          "wo": "Energie › Start › Raunächte und Jahresfeste",
          "foto": "ursprung_sterne",
          "ziel": "raunaechte"
        },
        {
          "titel": "Akten",
          "was": "Über hundert Themen mit echten Fotos und Dokumenten, von Geheimbünden über Tesla bis zu versunkenen Welten. Es steht dabei, was erzählt wird und was in den Unterlagen steht.",
          "wo": "Akten auf der Startseite von Materie, Vorhang und Ursprung",
          "foto": "vorhang_leaks"
        },
        {
          "titel": "Eine Suche für die ganze App",
          "was": "Ein Suchfeld findet jetzt alles in allen vier Welten: Bücher, Lehren, Akten, Symbole, versteckte Botschaften, Orte, Videos und Werkzeuge. Wenn ein Teil gerade nicht erreichbar ist, sagt dir die Suche das.",
          "wo": "Lupe oben in jeder Welt und „Suche“ auf der Startseite",
          "foto": "materie_recherche",
          "ziel": "suche"
        },
        {
          "titel": "Bücherregal",
          "was": "In jeder Welt steht ein Regal mit ganzen Büchern, die du in der App wie ein echtes Buch durchblätterst. Deine letzte Seite bleibt gemerkt.",
          "wo": "Reiter Wissen in jeder Welt",
          "foto": "materie_lesezeichen"
        },
        {
          "titel": "Symbol-Lexikon",
          "was": "Schlag nach, woher ein Zeichen kommt, was es früher bedeutete und wofür es heute steht.",
          "wo": "Vorhang › Symbol-Lexikon",
          "foto": "vorhang_symbole",
          "ziel": "symbole"
        },
        {
          "titel": "Eine Liste für alle Nachrichten",
          "was": "Nachrichten aus allen vier Welten stehen jetzt in einer Liste. Ein Tipp führt dich genau dorthin, worum es geht. Auch neue Bücher, Akten, Orte und Videos meldet dir die App dort.",
          "wo": "Glocke oben in jeder Welt und „Nachrichten“ auf der Startseite",
          "foto": "intro_neu",
          "ziel": "nachrichten"
        }
      ]
    },
    {
      "id": "2026-12-12",
      "titel": "Spurensuche, Detektor und eine neue Begrüßung",
      "items": [
        {
          "titel": "Spurensuche-Zeitleiste",
          "was": "Gib eine Person oder Firma ein und sieh alles mit Datum auf einer Zeitleiste: Ämter, Firmen, Geld, Abstimmungen und Artikel. Jeder Punkt hat einen Knopf zu seinem Beleg.",
          "wo": "Materie › Start › Spurensuche",
          "foto": "materie_spurensuche",
          "ziel": "spurensuche"
        },
        {
          "titel": "Manipulations-Detektor",
          "was": "Füge eine Werbung, eine Rede oder eine Nachricht ein. Die App markiert Druckmittel wie Zeitdruck oder Schmeichelei und zeigt, wie du dich schützt.",
          "wo": "Vorhang › Start › Manipulations-Detektor",
          "foto": "vorhang_detektor",
          "ziel": "detektor"
        },
        {
          "titel": "Neue Begrüßung",
          "was": "Neue Mitglieder werden mit Fotos durch die Bibliothek geführt, und jede Welt stellt sich beim ersten Besuch einmal kurz vor.",
          "wo": "Beim ersten Start und beim ersten Besuch einer Welt",
          "foto": "intro_halle"
        },
        {
          "titel": "Neuigkeiten wie diese",
          "was": "Nach jedem Update steht hier in einfachen Worten, was dazugekommen ist und wo du es findest.",
          "wo": "Nach jedem Update und unter Einstellungen › Neuigkeiten",
          "foto": "intro_neu"
        }
      ]
    }
  ]
}
''';

class NewsItem {
  const NewsItem({
    required this.title,
    required this.what,
    required this.where,
    required this.photo,
    required this.target,
  });

  factory NewsItem.fromJson(Map<String, dynamic> j) => NewsItem(
        title: '${j['titel'] ?? ''}',
        what: '${j['was'] ?? ''}',
        where: '${j['wo'] ?? ''}',
        photo:
            j['foto'] == null ? null : 'assets/images/tools/${j['foto']}.webp',
        target: j['ziel'] as String?,
      );

  final String title;
  final String what;
  final String where;
  final String? photo;

  /// Screen the "Ausprobieren" button opens, see whats_new_screen.dart.
  final String? target;
}

class NewsUpdate {
  const NewsUpdate(
      {required this.id, required this.title, required this.items});

  factory NewsUpdate.fromJson(Map<String, dynamic> j) => NewsUpdate(
        id: '${j['id'] ?? ''}',
        title: '${j['titel'] ?? ''}',
        items: (j['items'] is List ? j['items'] as List : const [])
            .whereType<Map<String, dynamic>>()
            .map(NewsItem.fromJson)
            .where((i) => i.title.isNotEmpty)
            .toList(),
      );

  final String id;
  final String title;
  final List<NewsItem> items;
}

/// The newest entry of this build.
NewsUpdate get currentNews => NewsUpdate.fromJson(
    ((jsonDecode(neuigkeitenJson) as Map<String, dynamic>)['updates'] as List)
        .first as Map<String, dynamic>);

/// Marker of the news line in a patch changelog: '@@' and the entry as hex
/// encoded UTF-8 JSON, so older app versions skip the line.
const newsLinePrefix = '@@';

/// The news sent with a changelog, or null when there is none or it is broken.
NewsUpdate? newsFromChangelog(String? raw) {
  if (raw == null) return null;
  for (final line in raw.split('\n')) {
    final l = line.trim();
    if (!l.startsWith(newsLinePrefix)) continue;
    final hex = l.substring(newsLinePrefix.length);
    if (hex.isEmpty ||
        hex.length.isOdd ||
        !RegExp(r'^[0-9a-f]+$').hasMatch(hex)) {
      return null;
    }
    try {
      final bytes = [
        for (var i = 0; i < hex.length; i += 2)
          int.parse(hex.substring(i, i + 2), radix: 16),
      ];
      final u = NewsUpdate.fromJson(
          jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>);
      return u.items.isEmpty ? null : u;
    } catch (_) {
      return null;
    }
  }
  return null;
}

/// The changelog without the news line, for the older plain list.
String withoutNewsLine(String raw) => raw
    .split('\n')
    .where((l) => !l.trim().startsWith(newsLinePrefix))
    .join('\n');
