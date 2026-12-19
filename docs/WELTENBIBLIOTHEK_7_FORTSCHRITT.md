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
| 21 | Automatische Kleinere Updates | Implementiert | Shorebird-Patches laden im Hintergrund; Update-Bildschirm und Neustart-Hinweis warten, solange ein Live-Raum oder Anruf läuft. Neu: "Später" lässt den Neustart-Zeitpunkt wählen (in 1 Stunde, heute 20 Uhr, beim nächsten Start); die Erinnerung bleibt auf dem Gerät gespeichert und kommt auch nach Rückkehr in die App (patch_restart_reminder.dart, Tests). Per Patch auslieferbar. Getestet erst, wenn CI grün und am Handy gesehen |
| 22 | Intelligente Apk-Installation | Implementiert | Nativer PackageInstaller-Session-Dienst (ApkInstaller.kt + ApkInstallReceiver, Kanal weltenbibliothek/apk_installer): Ergebnis je Status (abgebrochen, Signatur passt nicht, zu wenig Speicher, blockiert, ungültig) mit klarer Meldung; Bestätigung, die Android im Hintergrund nicht zeigen konnte, öffnet sich nach Rückkehr in die App; Abbruch lässt die geprüfte Datei liegen. Alte APKs ohne Kanal nutzen weiter die Intent-Installation (open_filex). Braucht neues APK-Release (nativ) |
| 23 | Intelligenter Berechtigungsassistent | Implementiert | Prüft canRequestPackageInstalls, öffnet die passende Einstellung, macht nach Rückkehr ohne neuen Download weiter. Neu: Gerätedaten nur auf dem Gerät (Hersteller, freier Speicher): Weg zum Schalter je Hersteller (Samsung, Xiaomi/Redmi/Poco, Huawei/Honor, sonst Android-Standard) und Speicher-Warnung vor dem Download (APK x2 + 150 MB). Hinweise mit Gerätedaten erst mit dem nächsten APK-Release, vorher Standardtexte |
| 24 | Self-Healing Update Engine | Implementiert | Teildatei + nur geprüfte 206, If-Range/ETag, HTTPS + feste Adressen, Größe, ZIP-Kopf, SHA-256, atomar, Aufräumen; gespeicherter Zustand, Fortsetzen, Neuversuche 5/15/45 s, Warten aufs Netz, Speicher-voll-Meldung; signiertes Manifest. Neu (nativ, nächstes Release): vor der Installation liest Android die APK - Paketname, Version, VersionCode (nicht älter) und Signatur-Schlüssel gegen die installierte App; falscher Schlüssel zeigt sofort die Deinstallier-Anleitung statt Fehlversuchen, kaputte Datei wird gelöscht und neu geladen. Offen: Manifest-Signatur wirkt erst, wenn das Geheimnis UPDATE_SIGNING_KEY beim Release genutzt wird (unverändert, nicht angefasst) |
| 25 | Live Update Control Center | Implementiert | Update-Zentrale (System, nur Admins): Release, Mindestversion, Größe, Prüfsumme, Unterschrift, Rollout-Stufe, Anhalten/Fortsetzen, Höchstanteil, Rückmeldungen je Version (jetzt mit "Download gestartet"), Gründe in Klartext (auch Installer-Status und APK-Prüfung), letzte Releases/Patches. Neu: Live-Ansicht laufender Downloads (GET /api/admin/updates/live, alle 15 s): Geräte laden / stehen still / warten / fertig / fehlgeschlagen mit Fortschritt. Anonym: Stufen 0/20/40/60/80 % mit zufälliger Lauf-Kennung je Update (v192, RLS nur Einfügen), keine Nutzer- oder Gerätekennung. Worker-Tests grün |
| 26 | Intelligenter Release-Manager | In Entwicklung | SHA-256, Größe, signiertes Manifest beim Release; Bekanntgabe erst nach Prüfung der veröffentlichten APK; Mindestversion bleibt; Stufen-Rollout 5/25/50/100 % + Pause/Deckel in app_config. Bewusst kein automatischer Stopp: die Rückmeldungen sind anonym und könnten gefälscht werden, ein Angreifer könnte so jedes Release anhalten. Den Stopp setzt der Admin in der Update-Zentrale (jetzt mit Live-Ansicht). Offen: automatischer Stopp erst nach dem Anmelde-Umbau (Rückmeldungen nur von echten Geräten) |
| 27 | App-Grössenoptimierung | Implementiert | Gemessen an v5.80.0 (294 MB, Inhaltsverzeichnis der Release-APK): lib/x86_64 64 MB (libapp 32, libflutter 16, WebRTC 15) obwohl abiFilters es ausschließen sollten; libapp je ARM 32-35 MB; Welten-Videos 44 MB; Audio 23 MB; Bilder 13 MB. Umgesetzt: Release baut nur noch android-arm + android-arm64 (shorebird --target-platform, auch im Ersatz-Build) - etwa 64 MB (22 %) kleiner, für ARM-Handys unsichtbar; die Universal-APK und alle Download-Adressen bleiben gleich; Patches laufen nur für die Architekturen des Releases. Jeder Release-Lauf schreibt die Größen-Aufteilung in die Zusammenfassung und warnt bei x86_64. Nicht gemacht (Risiko für Patches/Aussehen): --obfuscate/--split-debug-info, komprimierte Native-Libs, APK je ABI (bräuchte mehrere Adressen in app_config), Neukodierung der Videos/Audios. Wirkt ab dem nächsten APK-Release |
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
| 84 | Vier Individuelle Chat-Designs | Nicht begonnen |  |
| 85 | Premium-Chat-Oberfläche | Nicht begonnen |  |
| 86 | Circular Avatar Design | Nicht begonnen |  |
| 87 | Premium-Sprechblasen | Nicht begonnen |  |
| 88 | Dynamische Chat-Hintergründe | Nicht begonnen |  |
| 89 | Floating Message Bar | Nicht begonnen |  |
| 90 | Stimme 2.0 | Nicht begonnen |  |
| 91 | Kamera-Integration | Nicht begonnen |  |
| 92 | Multimedia-Galerie | Nicht begonnen |  |
| 93 | Intelligente Link-Vorschau | Nicht begonnen |  |
| 94 | Antwortdesign | Nicht begonnen |  |
| 95 | Reaktionen 2.0 | Nicht begonnen |  |
| 96 | Live-Verbindung | Nicht begonnen |  |
| 97 | Persönliche Chat-Themen | Nicht begonnen |  |
| 98 | Smart Chat Navigation | Nicht begonnen |  |
| 99 | Professionelle Profilkarten | Nicht begonnen |  |
| 100 | Private Chat-Räume | Nicht begonnen |  |
| 101 | Einheitliches Chat-System | Nicht begonnen |  |
| 102 | Responsive Chat Engine | Nicht begonnen |  |
| 103 | Atmosphärische Chat-Hintergründe | Nicht begonnen |  |
