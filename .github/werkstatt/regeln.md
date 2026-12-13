# Projektregeln der Werkstatt (gelten für jeden Bau)

## Technik
- Flutter/Dart (Android; Web nur als Prüfbau), Cloudflare Worker unter `workers/src/` (Routen in `routes/`, eingehängt in `workers/api-worker.js`), Supabase-Migrationen unter `supabase/migrations/`, Shorebird OTA.
- KEINE benannten Dart-3-Records (`({int a})`, `(a: 1)`): sie lassen den Web-Bau abstürzen. Positionale Records oder Klassen.
- Nur Icons verwenden, die im Code schon vorkommen (`git grep -ho 'Icons\.[a-z0-9_]*' -- lib`). Neue Icons fehlen auf installierten Handys.
- Neue Tabellen immer mit RLS. Service-Schlüssel nur im Worker, nie in der App.
- Migrationen: neue Datei, mehrfach ausführbar (`IF NOT EXISTS`), keine Daten löschen. Name `JJJJMMTT_v<nächste Nummer>_<thema>.sql`: sie läuft beim Livegang von selbst, ein Eintrag in einer Liste ist nicht nötig.
- Nur kostenlose Dienste: Workers AI, die Gratis-Kette in `workers/src/lib/ai.js`, offene APIs. Keine bezahlten Schlüssel, keine neuen Secrets.
- Secrets nie in Code, Logs oder Commits.
- Commits nur ASCII, Form `type(scope): text`.

## Inhalt und Optik
- Deutsche Oberfläche: kurz, klar, Alltagssprache, keine Angst- oder Werbesprache. Code-Kommentare englisch.
- Ruhig und dunkel, EIN Akzent Gold, Foto nur oben, keine bunten Verläufe. Vorhandene Bausteine aus `lib/widgets/wb/` nutzen.
- Nichts doppelt: erst suchen, ob es die Funktion schon gibt, dann ausbauen statt neu bauen.
- Keine Attrappen: jeder Knopf tut etwas Echtes, Fehler sagen dem Nutzer, was zu tun ist.
- Keine bestehende Funktion entfernen, außer der Auftrag sagt es ausdrücklich.
- Herkunft von Informationen immer sichtbar (Quelle + Link).
- Persönliche Daten der Nutzer nur auf dem Handy.

## Fertig heißt
- `flutter analyze` ohne Fehler, `flutter test` grün, Record-Guard grün.
- Mindestens ein Test für die neue Logik unter `test/`.
- Neue oder geänderte Bildschirme bekommen ein Vorschaubild: Datei `test_shots/werkstatt/auftrag_<nummer>_test.dart` mit `werkstattShot(...)` aus `test_shots/werkstatt/shot.dart` (ohne Server, mit Beispieldaten).
- Neue Funktionen sind in der App erreichbar (Route, Tab oder Knopf), nicht nur als Code vorhanden.
