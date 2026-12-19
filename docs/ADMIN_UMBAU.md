# Admin-Bereich: Prüfung und Umbau (W2, 19.12.2026)

Prüfung jeder Admin-Funktion von der Oberfläche über den Dienst und die
Worker-Route bis zur Tabelle. Danach Umbau der Navigation und des Aussehens.

## 1. Neue Gliederung

Startseite (ruhig, nur das Wichtige):

- Foto-Kopf mit Name, Rolle und Verbindungsstatus
- Nutzersuche und "Alles durchsuchen"
- **Braucht dich jetzt**: offene Meldungen, Namens-Anträge, Videos zur Freigabe,
  nicht zugestellte Mitteilungen, Störung eines Dienstes, angehaltene
  Update-Verteilung, eingeschalteter Schalter "maintenance". Ist nichts offen:
  "Alles erledigt".
- **Zustand**: Server (Worker, Datenbank, Live) und Updates (Version, Verteilung)
- **Bereiche**: sechs Foto-Karten, je Aufgabe eine Gruppe

| Gruppe | Bereiche |
|---|---|
| Inhalte | Module, Artikel, Videos · Videos (nur Moderation) · Videos freigeben · Werkstatt · Podcast · Wissenslücken |
| Mitglieder | Nutzer · Namens-Anträge · Online & Rollen · Zahlen & Entwicklung |
| Moderation | Meldungen |
| Live & Chat | Chat-Aufsicht |
| Kommunikation | Mitteilungen · Ankündigungen |
| System | Zustand & Updates (mit Update-Zentrale) · Schalter · Protokoll |

Zurück (Pfeil und Handy-Zurück) geht Bereich -> Gruppe -> Startseite -> raus.
Jede Gruppe und jeder Bereich zeigt nur, was die Rolle darf.

**Neuen Bereich hinzufügen** (z. B. "Karten"): in
`lib/screens/shared/world_admin_dashboard/admin_sections.dart` einen Eintrag
`_AdminSectionDef` an `_adminSectionRegistry` anhängen (Schlüssel, Gruppe,
Symbol, Titel, Untertitel, Rollenprüfung, Builder). Liegt das Widget in einer
neuen Datei dieses Ordners, zusätzlich `part 'world_admin_dashboard/<datei>.dart';`
in `lib/screens/shared/world_admin_dashboard.dart`. Sonst nichts.

## 2. Befunde und was geändert wurde

### Sicherheit

| Befund | Behebung |
|---|---|
| `DELETE/PUT /api/chat/messages/:id` übersprang die Besitzprüfung, wenn im Body `isAdmin: true` stand oder der Name fehlte. Jeder konnte jede Nachricht löschen oder ändern. | Worker prüft `isAdmin` nur noch mit gültigen Admin-Headern (HMAC + Rolle aus `profiles`); ohne Namen wird abgelehnt. Die App schickt bei Moderations-Aktionen die Admin-Header mit (`cloudflare_api_service.dart`). Test: `workers/admin-umbau.test.mjs`. |
| Unbekannte `/api/admin/*`-POSTs bekamen `{success:true}` ("Fallback POST"). Ein Tippfehler sah wie ein funktionierender Knopf aus. | Jetzt 404 mit deutscher Meldung (`unknownAdminRoute`). Kein Knopf der App nutzte den Fallback. |

### Knöpfe, die Erfolg meldeten, aber nichts taten

| Befund | Behebung |
|---|---|
| "Stummschalten auf Zeit" und "Shadow-Ban" schrieben `profiles.muted_until` / `shadow_banned`, der Chat las beides nie. | `getActiveRestrictionScopes` liest die Profil-Spalten mit: Stummschaltung sperrt den Chat bis zum Ablauf, Shadow-Ban speichert Nachrichten nicht. Die Anzeige "Deine Sperren" verrät keinen Shadow-Ban. |
| Schnellaktionen "Nutzer verwalten", "Chat moderieren", "System prüfen" in der Übersicht steuerten einen TabController, den es nicht mehr gab. | Entfernt, die Startseite führt direkt zu den Bereichen. "Online & Rollen" zeigt nur noch Online-Liste und Rollen-Hilfe. |
| System > "Sync" machte zwei gleiche Aufrufe, der zweite las einen Schlüssel, den der Worker nie schickt ("Legacy: 0"), und meldete bei Fehler "Alle Profile sind aktuell". | Ein Aufruf, Fehler werden gemeldet ("Profile abgleichen"). |
| "Erreichbar" (vorher "Uptime") zeigte ohne Prüfung grüne 100 %. Erklärung von "Fehlerrate" stimmte nicht. | Ohne Prüfung "–", Erklärungen richtig. |
| Hub-Zahlen wurden nach einer Aktion nie neu geladen. | Meldungen und Namens-Anträge melden Änderungen, Zurück lädt die Zahlen neu. |
| Ankündigung löschen: ein Tipp, ohne Rückfrage, ohne Rückmeldung bei Fehler. Video freigeben/ablehnen und Ankündigung planen: keine Rückmeldung bei Fehler. | Rückfrage beim Löschen, klare Meldung bei Erfolg und Fehler. |

### Zahlen

| Befund | Behebung |
|---|---|
| Heatmap nutzte Worker-Zeit (UTC): Spitzen um 1-2 Stunden verschoben. | Deutsche Zeit (`berlinWeekdayHour`), Test. Beschriftung passt jetzt zu den Zellen (3 Zellen je Label). |
| Push-Statistik zeigte bei Ladefehler 0/0/0 als echte Zahlen. | Hinweis, dass die Zahlen nicht geladen wurden, mit "Nochmal". |
| Zahlen-Seite zeigte bei Fehler "0 online" und Nullkarten; Statistik-Fehler waren unsichtbar. | Fehleranzeige mit Wiederholen; fehlgeschlagene Statistik wird benannt. |
| "Top-Inhalte": Artikel-Liste immer leer (Worker liefert keine Lesezahlen), "Plays" immer leer, Videos sind die neuesten statt der meistgesehenen. | Ehrlich benannt: "Neue Inhalte" / "Zuletzt freigegebene Videos", keine leeren Zahlen. |
| Datumsbeschriftung im Balkendiagramm konnte abstürzen (`substring(5)`). | Sicher gekürzt. |

### Fehlermeldungen

Überall, wo rohe Texte erschienen (`$e`, `HTTP 500: {...}`, nackte Statuscodes,
Server-Body), stehen jetzt einfache deutsche Sätze (`_adminErr`,
`_adminHttpErr`, `_lastAdminError` in `widgets.dart`): Meldungen, Protokoll,
Namens-Anträge, Module, Modul-Fortschritt, Modulzugang, Mitteilungen, Nutzer,
Chat-Aufsicht.

Listen, die bei Fehler leer blieben und "keine Daten" vortäuschten, zeigen
jetzt einen Fehler mit "Nochmal versuchen": Schalter, Ankündigungen, Videos
freigeben, Protokoll, Namens-Anträge, Mitteilungs-Verlauf (vorher endloser
Ladekreis), Zahlen, Chat-Räume (vorher blieben die Nachrichten des vorigen
Raums stehen), Versions-Einstellungen.

### Doppelte und verwirrende Einträge

| Befund | Entscheidung |
|---|---|
| Meldungen waren dreifach erreichbar: Moderation > Meldungen, Übersicht > "Moderation-Queue" (genau dasselbe Widget) und Übersicht-Karte mit eigenem Blatt (nur Ansehen + Erledigen, eine Teilmenge). | Zusammengeführt zu **einem** Bereich "Meldungen" (alle Funktionen des großen Postfachs, das kleine Blatt konnte nichts zusätzlich). |
| Steuerung bündelte Schalter, Ankündigungen und Video-Freigabe ohne Zusammenhang. | Aufgeteilt nach Aufgabe: Schalter -> System, Ankündigungen -> Kommunikation, Videos freigeben -> Inhalte. Nichts entfernt. |
| Protokoll bündelte Audit-Log und Namens-Anträge. | Namens-Anträge -> Mitglieder, Protokoll -> System. |
| "Werkstatt" und "Modul-Werkstatt" waren zwei Schlüssel für dasselbe. | Ein Bereich "Werkstatt" (Haupt-Admin: Bauen + Inhalte, sonst Modul-Werkstatt). |
| Videos in "Module, Artikel, Videos" und "Videos freigeben" | Bleiben beide: verschiedene Widgets (volle Verwaltung mit Stapel-Freigabe vs. schnelle Freigabe-Liste). |
| Englische Wörter (Uptime, Sync, Live-Roster, Hard-Delete, Broadcast, Body, Deeplink, Flags, Insights, Global) | Deutsch. Rohe Status (`requested`, `open` ...) übersetzt. |
| Hinweise "Diagnose in der Übersicht" | Zeigen auf System > Zustand & Updates. |

### Aussehen und Bedienung

- Dunkel-Gold wie die App statt Lila: Gold für Text/Symbole, Bronze
  (`#8A6A1F`, 5:1 zu Weiß) für Flächen hinter weißer Schrift.
- Echte Fotos aus `assets/images` als Kopf der Startseite und jeder Gruppe.
- Fließtext weiß/white70 auf fast Schwarz (WCAG AA), Mindestgröße 13 auf den
  neuen Seiten, Abschnittstitel aufgehellt.
- Kacheln mindestens 60-76 px hoch, Knöpfe mindestens 48 px.
- Bildschirmleser: Gruppen und Bereiche sind als Knopf mit Titel und
  Beschreibung beschriftet.

## 3. Offen (nicht in diesem Umbau)

- **Schalter (`feature_flags`) wirken in der App noch nicht**: Der Worker
  speichert sie, keine App-Funktion liest sie. Der Bereich sagt das jetzt
  offen. Eine echte Wartungs-Sperre braucht eine öffentliche Lese-Route und
  eine Prüfung beim App-Start.
- Admin-HMAC-Geheimnis liegt im App-Build (bestehender Aufbau, siehe
  CLAUDE.md "Auth-Refactor").
- Chat-Besitzprüfung läuft weiter über den Nutzernamen (InvisibleAuth).
- Worker-Zeilengrenzen (z. B. `limit=1000` bei Aktivität) können große Zahlen
  kappen; ungeprüft gegen die Supabase-Einstellung `max_rows`.
- Ältere Bereiche (Werkstatt, Inhalte, Nutzer) haben noch viele kleine
  Schriften (9-11 px) und white24/white38-Texte; die neuen Seiten und die
  Fehlermeldungen sind angepasst, eine vollständige Überarbeitung dieser
  großen Dateien steht aus.
- Nicht mehr erreichbare Alt-Widgets (`_ModerationSheet`,
  `_ModerationQueueScreen`, `_ModerationHub`, `_ControlTab`,
  `_AuditReportsWrapper`, `_SpiritStatsTab`) sind im Code geblieben.
