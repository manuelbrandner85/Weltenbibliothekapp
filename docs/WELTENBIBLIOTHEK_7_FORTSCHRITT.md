# Weltenbibliothek 7.0 - Fortschritt

Stand: 18.12.2026 (3. Etappe). Alle Punkte freigegeben ausser Nr. 31.
Statuswerte: Nicht begonnen, Analysiert, In Entwicklung, Implementiert,
Getestet, Freigabebereit, Blockiert, Ausgeschlossen.
Ein Punkt ist erst fertig, wenn seine Tests gruen sind.

Reihenfolge: Phase 1 Analyse - 2 Update-Engine - 3 LiveKit - 4 Live 3.0 -
5 Chat 3.0 - 6 Quellen - 7 Vier-Welten-Intelligenz - 8 Kreativstudio -
9 Administration - 10 Abnahme.

## Phase 1 - Befund (18.12.2026)

- `apk_download_service.dart`: Beim Fortsetzen wurde jede Antwort unter
  400 an die Teildatei angehaengt, auch ein volles HTTP 200. Ergebnis: zu
  grosse, kaputte APK, Installer meldet "Paket ungueltig". Behoben.
- Keine Pruefsumme, keine Groessenpruefung, kein Adress-Check vor dem
  Installieren. Behoben (SHA-256 + Groesse aus `app_config`, v178).
- Release-Workflow setzte die Mindestversion bei jedem Release auf die
  vorige Version (Zwangs-Update fuer alle Aelteren). Geaendert.
- Installation laeuft ueber `open_filex` (Intent), kein PackageInstaller,
  keine Pruefung von `canRequestPackageInstalls()`. Naechster Schritt.

## Alle Punkte

| Nr. | Punkt | Status | Stand / Blockade |
|---|---|---|---|
| 1 | 12Ft-Alternative | Nicht begonnen |  |
| 2 | Libgen-Alternative | Nicht begonnen |  |
| 3 | Sci-Hub-Alternative | Nicht begonnen |  |
| 4 | Alternativeto | Nicht begonnen |  |
| 5 | Justwatch | Nicht begonnen | JustWatch hat keine freie offizielle Schnittstelle: Freigabe/Alternative nötig |
| 6 | Internet Archive | Nicht begonnen |  |
| 7 | Project Gutenberg | Nicht begonnen |  |
| 8 | Pdfdrive-Alternative | Nicht begonnen |  |
| 9 | Open Culture | Nicht begonnen |  |
| 10 | Wolframalpha | Nicht begonnen | WolframAlpha braucht einen Zugangsschlüssel: nur mit Freigabe |
| 11 | Photopea | Nicht begonnen |  |
| 12 | Squoosh | Nicht begonnen |  |
| 13 | Remove.Bg | Nicht begonnen | remove.bg ist kostenpflichtig: nur freie Alternative ohne Freigabe |
| 14 | Cleanup.Pictures | Nicht begonnen |  |
| 15 | Unscreen-Alternative | Nicht begonnen |  |
| 16 | Carbon | Nicht begonnen |  |
| 17 | Ray.So | Nicht begonnen |  |
| 18 | Shots.So | Nicht begonnen |  |
| 19 | Smartmockups-Alternative | Nicht begonnen |  |
| 20 | Have I Been Pwned | Nicht begonnen | E-Mail-Prüfung braucht bezahlten Schlüssel: nur freie Passwort-Bereichsprüfung, Passwort verlässt das Gerät nie |
| 21 | Automatische Kleinere Updates | In Entwicklung | Shorebird-Patches laden im Hintergrund; Update-Bildschirm und Neustart-Hinweis warten, solange ein Live-Raum oder Anruf läuft, und erscheinen danach von selbst. Offen: Neustart-Zeitpunkt wählbar ("später") |
| 22 | Intelligente Apk-Installation | In Entwicklung | Geprüfte APK geht an den Android-Installer, Fortsetzen nach Rückkehr. Offen: nativer PackageInstaller-Session-Dienst (braucht neues Release) |
| 23 | Intelligenter Berechtigungsassistent | Getestet | Prüft canRequestPackageInstalls (permission_handler), öffnet die passende Einstellung, macht nach Rückkehr ohne neuen Download weiter. Offen: Gerätedaten (Hersteller, Speicher) für Hinweise |
| 24 | Self-Healing Update Engine | Getestet | Teildatei + nur geprüfte 206, If-Range/ETag, HTTPS + feste Adressen, Größe, ZIP-Kopf, SHA-256, atomar, Aufräumen; gespeicherter Zustand, Fortsetzen nach Abbruch, Neuversuche 5/15/45 s, Warten aufs Netz, Speicher-voll-Meldung; signiertes Manifest (ECDSA P-256, Paketname, Version). Blockiert: Signatur aktiv erst, wenn das Geheimnis UPDATE_SIGNING_KEY gesetzt ist; Signatur-/VersionCode-Prüfung der APK selbst braucht neues Release |
| 25 | Live Update Control Center | In Entwicklung | Update-Zentrale in der Verwaltung (System, nur Root-Admin): Release, Mindestversion, Größe, Prüfsumme, Unterschrift, aktuelle Rollout-Stufe, Anhalten/Fortsetzen, Höchstanteil, Rückmeldungen je Version mit Fehlerquote und Gründen, letzte Releases/Patches; Änderungen im Admin-Protokoll. Offen: Live-Ansicht laufender Downloads |
| 26 | Intelligenter Release-Manager | In Entwicklung | SHA-256, Größe, signiertes Manifest beim Release; Bekanntgabe erst nach Prüfung der veröffentlichten APK; Mindestversion bleibt (auch im Sync); Stufen-Rollout 5/25/50/100 % + Pause/Deckel in app_config. Kein automatischer Stopp aus anonymen Meldungen (fälschbar), Stopp setzt der Admin. Offen: automatischer Stopp nach Anmelde-Umbau |
| 27 | App-Grössenoptimierung | Nicht begonnen |  |
| 28 | Vier-Welten-Intelligenz | Nicht begonnen |  |
| 29 | Lebendiges Wissensuniversum | Nicht begonnen |  |
| 30 | Kaninchenbau 3.0 | Nicht begonnen |  |
| 31 | Ausdrücklich Nicht Freigegeben | Ausgeschlossen | Ausdrücklich nicht freigegeben (Quellenkompass). Vorhandene Quellenangaben bleiben. |
| 32 | Vier Ki-Mentoren 2.0 | Nicht begonnen |  |
| 33 | Lebendiges Geschichtsbuch | Nicht begonnen |  |
| 34 | Archiv Der Menschheit | Nicht begonnen |  |
| 35 | Symbol-Dna | Nicht begonnen |  |
| 36 | Medien-Wahrheitslabor | Nicht begonnen |  |
| 37 | Spirituelle Weltbibliothek | Nicht begonnen |  |
| 38 | Persönlicher Bewusstseinsweg | Nicht begonnen |  |
| 39 | Interaktives Weltobservatorium | Nicht begonnen |  |
| 40 | Intelligente Themenbeobachtung | Nicht begonnen |  |
| 41 | Forschungsräume | Nicht begonnen |  |
| 42 | Bibliothek Ohne Internet | Nicht begonnen |  |
| 43 | Intelligenter Lese- Und Lernbegleiter | Nicht begonnen |  |
| 44 | Persönlicher Wissenstresor | Nicht begonnen |  |
| 45 | Selbstlernende Bibliothek | Nicht begonnen |  |
| 46 | Zeitreise-Modus | Nicht begonnen |  |
| 47 | Intelligenter Entdeckungsmodus | Nicht begonnen |  |
| 48 | Vier Individuelle Live-Designs | Nicht begonnen |  |
| 49 | Komplett Neue Livestream-Oberfläche | Nicht begonnen |  |
| 50 | Intelligent Speaker View | Nicht begonnen |  |
| 51 | Master Audio Engine | Nicht begonnen |  |
| 52 | Adaptive Video Engine | Nicht begonnen |  |
| 53 | Smart Reconnect | Nicht begonnen |  |
| 54 | Talkshow-Modus | Nicht begonnen |  |
| 55 | Veranstaltungsmodus | Nicht begonnen |  |
| 56 | Themenräume | Nicht begonnen |  |
| 57 | Regieraum | Nicht begonnen |  |
| 58 | Digitales Wartezimmer | Nicht begonnen |  |
| 59 | Zuschauer-Modus | Nicht begonnen |  |
| 60 | Live Whiteboard | Nicht begonnen |  |
| 61 | Live-Recherche | Nicht begonnen |  |
| 62 | Live-Übersetzung | Nicht begonnen |  |
| 63 | Ki-Live-Assistent | Nicht begonnen |  |
| 64 | Intelligente Fragerunde | Nicht begonnen |  |
| 65 | Moderation 2.0 | Nicht begonnen |  |
| 66 | Live-Aufzeichnungen 2.0 | Nicht begonnen |  |
| 67 | Replay Intelligence | Nicht begonnen |  |
| 68 | Veranstaltungsplanung | Nicht begonnen |  |
| 69 | Smart Picture-In-Picture | Nicht begonnen |  |
| 70 | Live Studio | Nicht begonnen |  |
| 71 | Gemeinsames Medienerlebnis | Nicht begonnen |  |
| 72 | Technischer Live-Gesundheitsmonitor | Nicht begonnen |  |
| 73 | Neue Teilnehmerdarstellung | Nicht begonnen |  |
| 74 | Professioneller Regieraum | Nicht begonnen |  |
| 75 | Persönlicher Live-Sendeplan | Nicht begonnen |  |
| 76 | Ki-Livestream-Archiv | Nicht begonnen |  |
| 77 | Technische Generalüberholung Livekit | Nicht begonnen |  |
| 78 | Intelligenter Live-Hintergrundmodus | Nicht begonnen |  |
| 79 | Circular Premium Design | Nicht begonnen |  |
| 80 | Dynamische Leuchtringe | Nicht begonnen |  |
| 81 | Dynamische Teilnehmeranordnung | Nicht begonnen |  |
| 82 | Premium-3D-Oberfläche | Nicht begonnen |  |
| 83 | Intelligent Camera Control | Nicht begonnen |  |
| 84 | Vier Individuelle Chat-Designs | Implementiert | ChatWorldStyle: Labor (Materie), Aura (Energie), Samtbühne (Vorhang), Steinkreis (Ursprung) - eigene Farben, Ecken, Licht, Teilchen; beide Chat-Screens nutzen es |
| 85 | Premium-Chat-Oberfläche | Implementiert | Gemeinsame Bausteine in lib/widgets/chat (Blase, Avatar, Leiste, Kompass); Kontrast AA per Test geprüft |
| 86 | Circular Avatar Design | Implementiert | ChatAvatar: Ring im Weltton, Foto/Emoji/Initialen, Online-Punkt, 44-px-Tippfläche |
| 87 | Premium-Sprechblasen | Implementiert | ChatMessageBubble: Weltform, Gruppierung, Zeit, bearbeitet, Lesehaken, Hervorheben nach Sprung |
| 88 | Dynamische Chat-Hintergründe | Implementiert | ChatAtmosphereBackground: Raumfoto je Welt, Licht nach Tageszeit und Betrieb, ruhige Teilchen (aus bei "Bewegung reduzieren") |
| 89 | Floating Message Bar | Implementiert | ChatFloatingBar: schwebende Glasleiste über dem Raum, Eingabe, Antwort-Zitat, Sprachstatus |
| 90 | Stimme 2.0 | Implementiert | Sprachnachrichten: Tempo 1x/1,5x/2x (gemerkt), Spulen per Tippen/Ziehen, Kontrast; Senden über bestehenden Upload |
| 91 | Kamera-Integration | Implementiert | Kamera im Anhang-Menü beider Chats und in privaten Räumen, Kamera-Erlaubnis wird erfragt; bestehender Bild-Upload (5 MB) |
| 92 | Multimedia-Galerie | Implementiert | Chat-Kompass: Reiter Bilder (Großansicht, lange drücken = im Chat zeigen), Sprache, Links |
| 93 | Intelligente Link-Vorschau | Implementiert | Worker /api/chat/link-preview mit SSRF-Schutz (nur öffentliche Ziele, IPv6-Allowlist, jede Weiterleitung neu geprüft, Bild-Host geprüft, 5 s / 256 KB), Karte mit Video/PDF/Lexikon-Kennung; node-Tests |
| 94 | Antwortdesign | Implementiert | ChatReplyQuote im Zitat und über der Eingabe; Tippen springt zum Original (mit Hinweis, wenn nach 6 h gelöscht) |
| 95 | Reaktionen 2.0 | Implementiert | ChatReactionsBar: sortiert, eigene hervorgehoben, lange drücken = wer hat reagiert |
| 96 | Live-Verbindung | Implementiert | ChatConnectionLine unter dem Titel: Live / verbindet neu / offline mit Punkt und Text |
| 97 | Persönliche Chat-Themen | Implementiert | Aussehen je Welt: Hintergrund (Welt, Bibliothek, 4 Naturorte), Schriftgröße, Helligkeit, Bewegung, kompakt; gespeichert |
| 98 | Smart Chat Navigation | Implementiert | Chat-Kompass: Ganz nach oben, Erste neue, vor 1/3/5 Std., Neueste, Erwähnungen, Antworten an dich; genauer Sprung statt Schätzung |
| 99 | Professionelle Profilkarten | Implementiert | Profilkarte: neuer Knopf "Privat schreiben" (öffnet Einladung in privaten Raum) |
| 100 | Private Chat-Räume | Implementiert | Migration v197 + Worker /api/private/*: nur Eingeladene, die annehmen, lesen (RLS); nur Besitzer lädt ein; Sperren/Bann beachtet; Annehmen/Ablehnen; Bild + Sprache; 6-h-Löschung. Migration läuft erst nach Merge auf main |
| 101 | Einheitliches Chat-System | In Entwicklung | Beide Chat-Screens nutzen dieselben Bausteine (Blase, Reaktionen, Zitat, Hintergrund, Leiste, Kompass, Sprung). Die zwei Screens sind noch nicht zu einem zusammengelegt; Flag sharedWeltLiveChat bleibt aus |
| 102 | Responsive Chat Engine | Implementiert | Blasenbreite nach Bildschirm (Handy 80 %, Tablet 62 %, max. 560 px), Leiste max. 760 px mittig, Schriftgröße wählbar |
| 103 | Atmosphärische Chat-Hintergründe | Implementiert | Siehe 88: Licht atmet langsam, stärker bei viel Betrieb, nachts dunkler; fotoreale Raumbilder je Welt |
