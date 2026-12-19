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
| 1 | 12Ft-Alternative | Getestet | Materie > Werkzeuge > Frei lesen > Artikel frei: DOI/Link -> freie Fassung (Unpaywall), vorhandene Archiv-Kopie (Wayback), Titelsuche (OpenAlex). Keine Umgehung von Bezahlschranken. `frei_lesen_screens.dart`, `services/frei/frei_quellen.dart` |
| 2 | Libgen-Alternative | Getestet | Frei lesen > Buecher: Project Gutenberg (OPDS), Open Library (nur frei/ausleihbar), Internet Archive Texte. Keine Schattenbibliotheken |
| 3 | Sci-Hub-Alternative | Getestet | Wiederverwendet: Studien > Ganz lesbar (OpenAlex). Neu daneben: Offene Zeitschriften (DOAJ + arXiv). Nur Open Access |
| 4 | Alternativeto | Getestet | Werkzeuge > Freie Programme: gepruefte Liste (Stand 19.12.2026) freier Open-Source-Alternativen + Verweise auf die freien Werkzeuge der App. `data/freie_programme.dart` |
| 5 | Justwatch | Getestet | JustWatch hat keine freie Schnittstelle, daher Ersatz: Freie Kultur > Wo laeuft das? Streaming-Links aus Wikidata-Katalognummern (Netflix, Prime, Disney+, Apple TV, HBO Max, ARD ...), Mediatheken ueber MediathekViewWeb, gemeinfreie Filme im Internet Archive. Ob ein Titel im eigenen Land gerade laeuft, zeigt nur der Dienst selbst. `film_finder.dart` |
| 6 | Internet Archive | Getestet | Freie Kultur > Internet Archive: Suche in Texten, Filmen, Ton (advancedsearch). Webseiten-Fassungen: vorhandenes Werkzeug Fruehere Fassungen + Artikel frei |
| 7 | Project Gutenberg | Getestet | In Frei lesen > Buecher enthalten (OPDS-Feed, Lesen in der App). Bestehende Buecher-Bibliothek bleibt unveraendert |
| 8 | Pdfdrive-Alternative | Getestet | Frei lesen > PDFs: nur Treffer mit erlaubtem direktem PDF (OpenAlex, arXiv, Open Library/Internet Archive, DOAJ) |
| 9 | Open Culture | Getestet | Freie Kultur > Hoerbuecher (LibriVox + Internet Archive librivoxaudio) und gemeinfreie Filme unter Wo laeuft das? |
| 10 | Wolframalpha | Getestet | Kein Schluessel: eigener Rechner auf dem Geraet (Rechnen > Rechner): Grundrechnen, Prozent, Wurzel, Winkel, Log, Fakultaet, Einheiten in 9 Arten. `services/frei/rechner.dart` |
| 11 | Photopea | Getestet | Bildwerkstatt > Bearbeiten: Helligkeit, Kontrast, Farbe, Waerme, 6 Filter, Drehen, Spiegeln, Zuschneiden, Teilen als PNG. Alles auf dem Geraet. `services/frei/bild_werkzeuge.dart` |
| 12 | Squoosh | Getestet | Bildwerkstatt > Verkleinern: JPG/PNG, Qualitaet, laengste Seite, Groesse vorher/nachher |
| 13 | Remove.Bg | Getestet | Bildwerkstatt > Freistellen: farbbasiert auf dem Geraet (ruhiger Hintergrund vom Rand + Tippen auf Reste). Ein KI-Modell braeuchte ein natives Plugin (neues Release) oder einen Bezahldienst: nicht gebaut |
| 14 | Cleanup.Pictures | Getestet | Bildwerkstatt > Wegmalen: Pinsel-Markierung, Auffuellen aus der Umgebung (von aussen nach innen + Glaetten), Zurueck. Ohne KI-Modell, gut fuer kleine Stellen |
| 15 | Unscreen-Alternative | Blockiert | Hintergrund aus Videos entfernen braucht Video-Dekodierung + Segmentierungsmodell als natives Plugin (neues Release, grosse App). Mit Pure-Dart nicht sinnvoll machbar; kein Bezahldienst ohne Freigabe |
| 16 | Carbon | Getestet | Gestalten > Code als Bild: Farben je Sprache (8 Sprachen + automatisch), 5 Stile, Fensterknoepfe, Zeilennummern, Rand, Schrift, Teilen als PNG. `gestalten_tools.dart`, `services/frei/code_farben.dart` |
| 17 | Ray.So | Getestet | Zusammen mit 16 (Verlaufs-Hintergruende, Fensterstil) |
| 18 | Shots.So | Getestet | Gestalten > Mockup: Handy, Tablet, Laptop, Browser mit Verlaufs-Hintergrund und Schatten, Teilen als PNG |
| 19 | Smartmockups-Alternative | Getestet | Zusammen mit 18: zusaetzlich Bilderrahmen und Poster an der Wand |
| 20 | Have I Been Pwned | Getestet | Internet & Sicherheit > Passwort: k-Anonymitaet, nur 5 Zeichen des SHA-1 verlassen das Geraet, Add-Padding. E-Mail-Pruefung: vorhandenes Werkzeug E-Mail (XposedOrNot, frei) wiederverwendet und verlinkt |
| 21 | Automatische Kleinere Updates | In Entwicklung | Shorebird-Patches laden im Hintergrund; Update-Bildschirm und Neustart-Hinweis warten, solange ein Live-Raum oder Anruf läuft, und erscheinen danach von selbst. Offen: Neustart-Zeitpunkt wählbar ("später") |
| 22 | Intelligente Apk-Installation | In Entwicklung | Geprüfte APK geht an den Android-Installer, Fortsetzen nach Rückkehr. Offen: nativer PackageInstaller-Session-Dienst (braucht neues Release) |
| 23 | Intelligenter Berechtigungsassistent | Getestet | Prüft canRequestPackageInstalls (permission_handler), öffnet die passende Einstellung, macht nach Rückkehr ohne neuen Download weiter. Offen: Gerätedaten (Hersteller, Speicher) für Hinweise |
| 24 | Self-Healing Update Engine | Getestet | Teildatei + nur geprüfte 206, If-Range/ETag, HTTPS + feste Adressen, Größe, ZIP-Kopf, SHA-256, atomar, Aufräumen; gespeicherter Zustand, Fortsetzen nach Abbruch, Neuversuche 5/15/45 s, Warten aufs Netz, Speicher-voll-Meldung; signiertes Manifest (ECDSA P-256, Paketname, Version). Blockiert: Signatur aktiv erst, wenn das Geheimnis UPDATE_SIGNING_KEY gesetzt ist; Signatur-/VersionCode-Prüfung der APK selbst braucht neues Release |
| 25 | Live Update Control Center | In Entwicklung | Update-Zentrale in der Verwaltung (System, nur Root-Admin): Release, Mindestversion, Größe, Prüfsumme, Unterschrift, aktuelle Rollout-Stufe, Anhalten/Fortsetzen, Höchstanteil, Rückmeldungen je Version mit Fehlerquote und Gründen, letzte Releases/Patches; Änderungen im Admin-Protokoll. Offen: Live-Ansicht laufender Downloads |
| 26 | Intelligenter Release-Manager | In Entwicklung | SHA-256, Größe, signiertes Manifest beim Release; Bekanntgabe erst nach Prüfung der veröffentlichten APK; Mindestversion bleibt (auch im Sync); Stufen-Rollout 5/25/50/100 % + Pause/Deckel in app_config. Kein automatischer Stopp aus anonymen Meldungen (fälschbar), Stopp setzt der Admin. Offen: automatischer Stopp nach Anmelde-Umbau |
| 27 | App-Grössenoptimierung | Nicht begonnen |  |
| 28 | Vier-Welten-Intelligenz | Implementiert | Wissensraum "Vier Welten": ein Thema, Treffer je Welt aus App-Suche und Bibliothek, Brücken-Worte zwischen den Welten (lib/screens/wissensraum/vier_welten_screen.dart, services/wissensraum/welten_index.dart). |
| 29 | Lebendiges Wissensuniversum | Implementiert | Sternbild aller App-Einträge: Nachbarn über gemeinsame seltene Worte, Pfad, Zufallsstern (universum_screen.dart). |
| 30 | Kaninchenbau 3.0 | Implementiert | Spurbaum im Kaninchenbau: jeder Schritt mit Grund, Quellen, Notiz; Äste, Zurückspringen, "Meine Spuren", Teilen als Text (kb_spurbaum.dart, kb_spuren_screen.dart). Lokal auf dem Gerät. |
| 31 | Ausdrücklich Nicht Freigegeben | Ausgeschlossen | Ausdrücklich nicht freigegeben (Quellenkompass). Vorhandene Quellenangaben bleiben. |
| 32 | Vier Ki-Mentoren 2.0 | Implementiert | Mentor-Gedächtnis (zuletzt gelesen/gefragt, sichtbar, einzeln löschbar, abschaltbar) geht an den Worker (/api/mentor/chat, Feld weg, dann kein Cache); "Rat der Vier" fragt alle vier Mentoren mit Fundstellen. |
| 33 | Lebendiges Geschichtsbuch | Implementiert | Neun Kapitel mit eigenen Stationen plus Ursprung-Zeitleiste, Originalbild je Station aus Wikipedia/Commons mit Urheber und Lizenz. |
| 34 | Archiv Der Menschheit | Implementiert | Je Zeitalter gemeinfreie Commons-Bilder (P6216), Schriften (Internet Archive) und Bücher (Gutenberg), mit ehrlichem Hinweis bei Ausfall. |
| 35 | Symbol-Dna | Implementiert | Familie eines Zeichens aus dem Symbol-Lexikon (Verwandte in beide Richtungen), Zeitlinie mit geschätztem Alter, Bedeutungen je Kultur; Knopf in der Symbol-Seite. |
| 36 | Medien-Wahrheitslabor | Implementiert | Behauptung in fünf Schritten: Wer steckt dahinter (Wikidata), Archivkopie, veröffentlichte Prüfungen, Manipulationsmuster, Forschung + Bibliothek, KI-Einordnung über den Worker. Keine neuen Abzeichen (Punkt 31 bleibt aus). |
| 37 | Spirituelle Weltbibliothek | Implementiert | 14 Traditionen mit Einführung, Hinweis und freien Originalen (eigene Bibliothek, alte Texte der App, Gutenberg, Wikisource). |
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
