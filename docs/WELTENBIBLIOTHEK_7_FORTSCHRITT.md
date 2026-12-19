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
| 38 | Persönlicher Bewusstseinsweg | Implementiert | Startseite > Mein Wissen > Mein Weg: Stufe je Welt aus eigener Lesespur, Lektionen, Merkliste und Buchstand, naechste Schritte (weiterlesen, Lernkarten, leise Welt). Lesespur nur auf dem Handy, pausierbar, alles loeschbar. `services/mein_wissen/wissens_profil.dart`, `lese_spur.dart`, `screens/mein_wissen/mein_weg_screen.dart` |
| 39 | Interaktives Weltobservatorium | Implementiert | Mein Wissen > Weltblick: Erdbeben, Weltraumwetter (Kp), ISS, Naturereignisse (vorhandene Worker-Routen), Wetter am eigenen Ort erst nach Tippen, Wikipedia-Nachrichten des Tages (neu `/api/weltblick/wikipedia`). Jede Tafel mit Quelle. Verweis auf vorhandenes Welt heute. `weltblick.dart`, `workers/src/routes/weltblick.js` |
| 40 | Intelligente Themenbeobachtung | Implementiert | Mein Wissen > Themen beobachten: neue Art 'bibliothek' in research_watches, Cron meldet neue Buecher/Akten/Quellen der Bibliothek zum Thema, hoechstens 3 Mitteilungen pro Tag. Recherche-Beobachten bleibt unveraendert daneben. `themen_wache.dart`, `cron/watch.js`, Migration v200 |
| 41 | Forschungsräume | Implementiert | Mein Wissen > Forschungsräume: Raum je Thema mit Notizen, Links, Quellen; Einladung per Name mit Zustimmung (Eingeladene sehen nur Titel + Namen), 20 Einladungen/Tag je Person, 5/Tag je Empfaenger, 30 Tage Sperre nach Ablehnen, Einladungen abschaltbar, gesperrte/stumme Mitglieder koennen nichts anlegen. RLS, SQL-Test `supabase/tests/rooms.sql`. Migration v200 |
| 42 | Bibliothek Ohne Internet | Implementiert | Mein Wissen > Ohne Internet: alle aufs Handy geladenen Buecher mit Groesse, Gesamtspeicher, einzeln entfernen; verweist auf vorhandene Buch-Downloads. `ohne_internet_screen.dart`, `BuecherService.groesseAufDemHandy` |
| 43 | Intelligenter Lese- Und Lernbegleiter | Implementiert | Im Buch-Leser neuer Knopf Begleiter: Seite einfach erklaeren + schwere Woerter (neu `/api/lesen/stelle`, nur Woerter aus der Stelle), Kernaussagen, Lernfragen -> Lernkarten, Seite in den Tresor. Mein Wissen > Lesebegleiter: offene Buecher + faellige Karten. `buch_begleiter.dart`, `lese_hilfe.dart` |
| 44 | Persönlicher Wissenstresor | Implementiert | Mein Wissen > Wissenstresor: markierte Stellen, eigene Notizen, Merkliste, Lesezeichen an einem Ort, Suche, Export als Markdown (Teilen), in Forschungsraum legen, alles loeschbar. Nur auf dem Handy. `tresor.dart`, `tresor_screen.dart` |
| 45 | Selbstlernende Bibliothek | Implementiert | Mein Wissen > Fuer dich: Empfehlungen aus eigenen Themen (seltene Woerter zaehlen mehr, leise Welt bekommt Vorrang) mit Begruendung, Passt / Nicht fuer mich lernt mit, Liste was die Bibliothek ueber dich weiss mit Vergessen. Nur auf dem Handy. `wissens_profil.dart`, `fuer_dich_screen.dart` |
| 46 | Zeitreise-Modus | Implementiert | Mein Wissen > Zeitreise: Epochen von Urzeit bis Gegenwart, Jahr frei waehlbar (auch v. Chr.), zeigt Zeitleiste, Akten und Buecher der App aus dieser Zeit nach Welt, dazu Wikipedia 'An diesem Tag'. Zeitangaben der Akten werden gelesen (Jh., Jt., v. Chr., vor N Jahren). `zeitreise.dart` |
| 47 | Intelligenter Entdeckungsmodus | Implementiert | Mein Wissen > Entdecken: ueberraschende Paare aus zwei Welten mit gemeinsamem Thema, eigene Themen zuerst, gleiche Auswahl pro Tag, Neu mischen. `wissens_profil.dart` (verbindungen), `entdecken_screen.dart` |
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
