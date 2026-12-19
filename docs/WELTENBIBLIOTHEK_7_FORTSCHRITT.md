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
| 21 | Automatische Kleinere Updates | Implementiert | Shorebird-Patches laden im Hintergrund; Update-Bildschirm und Neustart-Hinweis warten, solange ein Live-Raum oder Anruf läuft. Neu: "Später" lässt den Neustart-Zeitpunkt wählen (in 1 Stunde, heute 20 Uhr, beim nächsten Start); die Erinnerung bleibt auf dem Gerät gespeichert und kommt auch nach Rückkehr in die App (patch_restart_reminder.dart, Tests). Per Patch auslieferbar. Getestet erst, wenn CI grün und am Handy gesehen |
| 22 | Intelligente Apk-Installation | Implementiert | Nativer PackageInstaller-Session-Dienst (ApkInstaller.kt + ApkInstallReceiver, Kanal weltenbibliothek/apk_installer): Ergebnis je Status (abgebrochen, Signatur passt nicht, zu wenig Speicher, blockiert, ungültig) mit klarer Meldung; Bestätigung, die Android im Hintergrund nicht zeigen konnte, öffnet sich nach Rückkehr in die App; Abbruch lässt die geprüfte Datei liegen. Alte APKs ohne Kanal nutzen weiter die Intent-Installation (open_filex). Braucht neues APK-Release (nativ) |
| 23 | Intelligenter Berechtigungsassistent | Implementiert | Prüft canRequestPackageInstalls, öffnet die passende Einstellung, macht nach Rückkehr ohne neuen Download weiter. Neu: Gerätedaten nur auf dem Gerät (Hersteller, freier Speicher): Weg zum Schalter je Hersteller (Samsung, Xiaomi/Redmi/Poco, Huawei/Honor, sonst Android-Standard) und Speicher-Warnung vor dem Download (APK x2 + 150 MB). Hinweise mit Gerätedaten erst mit dem nächsten APK-Release, vorher Standardtexte |
| 24 | Self-Healing Update Engine | Implementiert | Teildatei + nur geprüfte 206, If-Range/ETag, HTTPS + feste Adressen, Größe, ZIP-Kopf, SHA-256, atomar, Aufräumen; gespeicherter Zustand, Fortsetzen, Neuversuche 5/15/45 s, Warten aufs Netz, Speicher-voll-Meldung; signiertes Manifest. Neu (nativ, nächstes Release): vor der Installation liest Android die APK - Paketname, Version, VersionCode (nicht älter) und Signatur-Schlüssel gegen die installierte App; falscher Schlüssel zeigt sofort die Deinstallier-Anleitung statt Fehlversuchen, kaputte Datei wird gelöscht und neu geladen. Offen: Manifest-Signatur wirkt erst, wenn das Geheimnis UPDATE_SIGNING_KEY beim Release genutzt wird (unverändert, nicht angefasst) |
| 25 | Live Update Control Center | Implementiert | Update-Zentrale (System, nur Admins): Release, Mindestversion, Größe, Prüfsumme, Unterschrift, Rollout-Stufe, Anhalten/Fortsetzen, Höchstanteil, Rückmeldungen je Version (jetzt mit "Download gestartet"), Gründe in Klartext (auch Installer-Status und APK-Prüfung), letzte Releases/Patches. Neu: Live-Ansicht laufender Downloads (GET /api/admin/updates/live, alle 15 s): Geräte laden / stehen still / warten / fertig / fehlgeschlagen mit Fortschritt. Anonym: Stufen 0/20/40/60/80 % mit zufälliger Lauf-Kennung je Update (v192, RLS nur Einfügen), keine Nutzer- oder Gerätekennung. Worker-Tests grün |
| 26 | Intelligenter Release-Manager | Implementiert | SHA-256, Größe, signiertes Manifest beim Release; Bekanntgabe erst nach Prüfung der veröffentlichten APK; Mindestversion bleibt; Stufen-Rollout 5/25/50/100 % + Pause/Deckel in app_config; Stopp durch den Admin in der Update-Zentrale (Live-Ansicht). Neu (v203): automatische Pause, nie Rückbau, Mindestversion unberührt. Es zählen nur Meldungen angemeldeter Konten (Token im Worker geprüft, keine anonyme Geräte-Anmeldung, E-Mail bestätigt), laut auth.users älter als 7 Tage, nicht gesperrt, eine je Konto und Version, und nur wenn der Server dem Konto die Version vorher in seiner Rollout-Stufe angeboten hat (Stufe aus der Konto-Kennung; Pflicht-Updates zählen nicht). Regel: für die aktuelle Version ab dem letzten Fortsetzen Probleme ≥ max(5, 2 % der Konten mit Angebot) und ≥ 20 % der Meldungen. profiles.created_at ist jetzt vor Änderungen durch die App geschützt. Grund, Zeit und „Automatik“ stehen in app_config und im Admin-Protokoll; die Update-Zentrale zeigt die automatische Pause, der Admin setzt fort. Meldungen begrenzt auf 5 je Konto und Minute |
| 27 | App-Grössenoptimierung | Implementiert | Gemessen an v5.80.0 (294 MB, Inhaltsverzeichnis der Release-APK): lib/x86_64 64 MB (libapp 32, libflutter 16, WebRTC 15) obwohl abiFilters es ausschließen sollten; libapp je ARM 32-35 MB; Welten-Videos 44 MB; Audio 23 MB; Bilder 13 MB. Umgesetzt: Release baut nur noch android-arm + android-arm64 (shorebird --target-platform, auch im Ersatz-Build) - etwa 64 MB (22 %) kleiner, für ARM-Handys unsichtbar; die Universal-APK und alle Download-Adressen bleiben gleich; Patches laufen nur für die Architekturen des Releases. Jeder Release-Lauf schreibt die Größen-Aufteilung in die Zusammenfassung und warnt bei x86_64. Nicht gemacht (Risiko für Patches/Aussehen): --obfuscate/--split-debug-info, komprimierte Native-Libs, APK je ABI (bräuchte mehrere Adressen in app_config), Neukodierung der Videos/Audios. Wirkt ab dem nächsten APK-Release |
| 28 | Vier-Welten-Intelligenz | Getestet | Wissensraum "Vier Welten": ein Thema, Treffer je Welt aus App-Suche und Bibliothek, Brücken-Worte zwischen den Welten (lib/screens/wissensraum/vier_welten_screen.dart, services/wissensraum/welten_index.dart). |
| 29 | Lebendiges Wissensuniversum | Getestet | Sternbild aller App-Einträge: Nachbarn über gemeinsame seltene Worte, Pfad, Zufallsstern (universum_screen.dart). |
| 30 | Kaninchenbau 3.0 | Getestet | Spurbaum im Kaninchenbau: jeder Schritt mit Grund, Quellen, Notiz; Äste, Zurückspringen, "Meine Spuren", Teilen als Text (kb_spurbaum.dart, kb_spuren_screen.dart). Lokal auf dem Gerät. |
| 31 | Ausdrücklich Nicht Freigegeben | Ausgeschlossen | Ausdrücklich nicht freigegeben (Quellenkompass). Vorhandene Quellenangaben bleiben. |
| 32 | Vier Ki-Mentoren 2.0 | Getestet | Mentor-Gedächtnis (zuletzt gelesen/gefragt, sichtbar, einzeln löschbar, abschaltbar) geht an den Worker (/api/mentor/chat, Feld weg, dann kein Cache); "Rat der Vier" fragt alle vier Mentoren mit Fundstellen. |
| 33 | Lebendiges Geschichtsbuch | Getestet | Neun Kapitel mit eigenen Stationen plus Ursprung-Zeitleiste, Originalbild je Station aus Wikipedia/Commons mit Urheber und Lizenz. |
| 34 | Archiv Der Menschheit | Getestet | Je Zeitalter gemeinfreie Commons-Bilder (P6216), Schriften (Internet Archive) und Bücher (Gutenberg), mit ehrlichem Hinweis bei Ausfall. |
| 35 | Symbol-Dna | Getestet | Familie eines Zeichens aus dem Symbol-Lexikon (Verwandte in beide Richtungen), Zeitlinie mit geschätztem Alter, Bedeutungen je Kultur; Knopf in der Symbol-Seite. |
| 36 | Medien-Wahrheitslabor | Getestet | Behauptung in fünf Schritten: Wer steckt dahinter (Wikidata), Archivkopie, veröffentlichte Prüfungen, Manipulationsmuster, Forschung + Bibliothek, KI-Einordnung über den Worker. Keine neuen Abzeichen (Punkt 31 bleibt aus). |
| 37 | Spirituelle Weltbibliothek | Getestet | 14 Traditionen mit Einführung, Hinweis und freien Originalen (eigene Bibliothek, alte Texte der App, Gutenberg, Wikisource). |
| 38 | Persönlicher Bewusstseinsweg | Getestet | Startseite > Mein Wissen > Mein Weg: Stufe je Welt aus eigener Lesespur, Lektionen, Merkliste und Buchstand, naechste Schritte (weiterlesen, Lernkarten, leise Welt). Lesespur nur auf dem Handy, pausierbar, alles loeschbar. `services/mein_wissen/wissens_profil.dart`, `lese_spur.dart`, `screens/mein_wissen/mein_weg_screen.dart` |
| 39 | Interaktives Weltobservatorium | Getestet | Mein Wissen > Weltblick: Erdbeben, Weltraumwetter (Kp), ISS, Naturereignisse (vorhandene Worker-Routen), Wetter am eigenen Ort erst nach Tippen, Wikipedia-Nachrichten des Tages (neu `/api/weltblick/wikipedia`). Jede Tafel mit Quelle. Verweis auf vorhandenes Welt heute. `weltblick.dart`, `workers/src/routes/weltblick.js` |
| 40 | Intelligente Themenbeobachtung | Getestet | Mein Wissen > Themen beobachten: neue Art 'bibliothek' in research_watches, Cron meldet neue Buecher/Akten/Quellen der Bibliothek zum Thema, hoechstens 3 Mitteilungen pro Tag. Recherche-Beobachten bleibt unveraendert daneben. `themen_wache.dart`, `cron/watch.js`, Migration v200 |
| 41 | Forschungsräume | Getestet | Mein Wissen > Forschungsräume: Raum je Thema mit Notizen, Links, Quellen; Einladung per Name mit Zustimmung (Eingeladene sehen nur Titel + Namen), 20 Einladungen/Tag je Person, 5/Tag je Empfaenger, 30 Tage Sperre nach Ablehnen, Einladungen abschaltbar, gesperrte/stumme Mitglieder koennen nichts anlegen. RLS, SQL-Test `supabase/tests/rooms.sql`. Migration v200 |
| 42 | Bibliothek Ohne Internet | Getestet | Mein Wissen > Ohne Internet: alle aufs Handy geladenen Buecher mit Groesse, Gesamtspeicher, einzeln entfernen; verweist auf vorhandene Buch-Downloads. `ohne_internet_screen.dart`, `BuecherService.groesseAufDemHandy` |
| 43 | Intelligenter Lese- Und Lernbegleiter | Getestet | Im Buch-Leser neuer Knopf Begleiter: Seite einfach erklaeren + schwere Woerter (neu `/api/lesen/stelle`, nur Woerter aus der Stelle), Kernaussagen, Lernfragen -> Lernkarten, Seite in den Tresor. Mein Wissen > Lesebegleiter: offene Buecher + faellige Karten. `buch_begleiter.dart`, `lese_hilfe.dart` |
| 44 | Persönlicher Wissenstresor | Getestet | Mein Wissen > Wissenstresor: markierte Stellen, eigene Notizen, Merkliste, Lesezeichen an einem Ort, Suche, Export als Markdown (Teilen), in Forschungsraum legen, alles loeschbar. Nur auf dem Handy. `tresor.dart`, `tresor_screen.dart` |
| 45 | Selbstlernende Bibliothek | Getestet | Mein Wissen > Fuer dich: Empfehlungen aus eigenen Themen (seltene Woerter zaehlen mehr, leise Welt bekommt Vorrang) mit Begruendung, Passt / Nicht fuer mich lernt mit, Liste was die Bibliothek ueber dich weiss mit Vergessen. Nur auf dem Handy. `wissens_profil.dart`, `fuer_dich_screen.dart` |
| 46 | Zeitreise-Modus | Getestet | Mein Wissen > Zeitreise: Epochen von Urzeit bis Gegenwart, Jahr frei waehlbar (auch v. Chr.), zeigt Zeitleiste, Akten und Buecher der App aus dieser Zeit nach Welt, dazu Wikipedia 'An diesem Tag'. Zeitangaben der Akten werden gelesen (Jh., Jt., v. Chr., vor N Jahren). `zeitreise.dart` |
| 47 | Intelligenter Entdeckungsmodus | Getestet | Mein Wissen > Entdecken: ueberraschende Paare aus zwei Welten mit gemeinsamem Thema, eigene Themen zuerst, gleiche Auswahl pro Tag, Neu mischen. `wissens_profil.dart` (verbindungen), `entdecken_screen.dart` |
| 48 | Vier Individuelle Live-Designs | Implementiert | Vorhanden: eigenes Raumfoto und Weltfarbe je Welt (assets/live/room_*.webp, WbDesign.accent). Neu: Kreisbuehne in Weltfarbe, Tafel, Einblendungen |
| 49 | Komplett Neue Livestream-Oberfläche | Implementiert | Kreisbuehne als Standardansicht (live_circle_stage.dart), Buehnenleiste und Einblendungen; Sprecher- und Rasteransicht bleiben |
| 50 | Intelligent Speaker View | Implementiert | Vorhanden; neu ruhiger Fokus mit Haltezeit (SpeakerFocus 0,9 s / 2,5 s) statt Springen bei jedem Geraeusch |
| 51 | Master Audio Engine | Implementiert | Vorhanden: Rauschunterdrueckung, Echo, AGC, Lautstaerke je Person. Nichts neu gebaut |
| 52 | Adaptive Video Engine | Implementiert | Vorhanden: adaptiveStream, dynacast, simulcast, automatisch nur Ton bei schwachem Netz. Nichts neu gebaut |
| 53 | Smart Reconnect | Implementiert | Vorhanden: 5 Versuche, ab Versuch 3 nur Ton; neu Zaehler im Regieraum |
| 54 | Talkshow-Modus | Implementiert | Leitung + bis 4 Gaeste sprechen, Rechte setzt der Worker (lead action stage, can_publish), live_stage.js + live-stage.test.mjs |
| 55 | Veranstaltungsmodus | Implementiert | Buehne spricht, Publikum per Fragerunde; neue Beitretende ohne Sprechrecht (Webhook participant_joined) |
| 56 | Themenräume | Implementiert | Ein Live je Welt (Entscheidung 08.12.2026): Thema des Raums statt neuer Raeume, steht oben in der Buehnenleiste |
| 57 | Regieraum | Implementiert | Regieraum-Panel (LiveControlRoom): Art, Thema, Gaeste, Rundgang, Tafel, Faktencheck, Weiterleiten, Momente, Aufnahme, Mitsenden, Technik |
| 58 | Digitales Wartezimmer | Implementiert | Vorhanden: Vorraum vor dem Beitritt (Pre-Join, Kamera/Mikro testen, stumm beitreten). Nichts neu gebaut |
| 59 | Zuschauer-Modus | Implementiert | Vorhanden: stumm beitreten; neu im Talkshow-Modus echtes Nur-Zuhoeren mit Hinweis am Mikrofon |
| 60 | Live Whiteboard | Implementiert | Gemeinsame Tafel (live_whiteboard.dart), Linien 0..1, wer sprechen darf zeichnet, Leitung leert |
| 61 | Live-Recherche | Implementiert | Vorhanden: Recherche-Tafel mit Quellen und Abstimmung (Materie). Nichts neu gebaut |
| 62 | Live-Übersetzung | Implementiert | Untertitel uebersetzen ueber kostenlosen Worker /api/translate (Workers AI m2m100), 8 Sprachen, Zwischenspeicher |
| 63 | Ki-Live-Assistent | Implementiert | KI-Hilfe-Panel: Fragen zum Gespraech und Zusammenfassung aus den Untertiteln ueber /api/ai/ask (kostenlos), nur auf Tippen |
| 64 | Intelligente Fragerunde | Implementiert | Vorhanden (Fragerunde mit Einblenden/Anpinnen); neu Wortfilter fuer Fragen |
| 65 | Moderation 2.0 | Implementiert | Wortfilter im Live-Chat und in der Fragerunde (Absender und Empfaenger); Absender jetzt aus LiveKit statt aus dem Paket (Faelschung behoben) |
| 66 | Live-Aufzeichnungen 2.0 | Blockiert | Code fertig: Start/Stopp nur Leitung mit Token-Pruefung, live_recordings-Zeile per Webhook, Migration v196. Egress-Dienst auf dem VPS fehlt, Schritte in docs/LIVEKIT_EGRESS.md |
| 67 | Replay Intelligence | Blockiert | Momente merken (live_moments) werden Sprungmarken der Aufnahme; wartet auf Egress wie Nr. 66 |
| 68 | Veranstaltungsplanung | Implementiert | Vorhanden: Termine je Welt, Erinnern, Countdown, Push 10 Min vorher (live_schedules + Cron). Nichts neu gebaut |
| 69 | Smart Picture-In-Picture | Implementiert | Vorhanden: Bild-in-Bild; neu laeuft das Bild im PiP weiter, nur im Hintergrund ohne PiP pausiert |
| 70 | Live Studio | Implementiert | Vorhanden: Vorraum, Kamera, Bildschirm teilen; neu Kamera-Zoom und Licht (Nr. 83) |
| 71 | Gemeinsames Medienerlebnis | Implementiert | Vorhanden: zusammen YouTube schauen (CoWatch); neu gemeinsamer Rundgang. Nichts doppelt |
| 72 | Technischer Live-Gesundheitsmonitor | Implementiert | Technik-Teil im Regieraum: eigene Verbindung, schwache Verbindungen, nur Ton, Neuverbindungen |
| 73 | Neue Teilnehmerdarstellung | Implementiert | Kreise mit Statue oder Profilbild, Hand, Mikro aus, Dank-Zaehler, Name nur auf der Buehne |
| 74 | Professioneller Regieraum | Implementiert | Zusammengelegt mit Nr. 57 (ein Regieraum, keine zwei) |
| 75 | Persönlicher Live-Sendeplan | Implementiert | Vorhanden ueber Nr. 68 (Erinnern je Termin). Kein zweiter Sendeplan gebaut |
| 76 | Ki-Livestream-Archiv | Implementiert | KI-Zusammenfassung in die Mitschrift uebernehmen und wie bisher ins Archiv (live_transcripts) teilen |
| 77 | Technische Generalüberholung Livekit | Implementiert | Aufnahme-Route abgesichert (vorher ohne Anmeldung startbar), Metadaten werden zusammengefuehrt statt ueberschrieben, Fokus ohne Flackern |
| 78 | Intelligenter Live-Hintergrundmodus | Implementiert | Vorhanden: Vordergrunddienst haelt den Ton; neu pausieren fremde Bilder im Hintergrund |
| 79 | Circular Premium Design | Implementiert | Kreisbuehne: Fokus gross in der Mitte, Gaeste im Bogen, Publikum auf Reihen davor |
| 80 | Dynamische Leuchtringe | Implementiert | Leuchtring je Kreis, waechst mit der Lautstaerke (audioLevel), ruhiges Atmen, Gold fuer die Leitung |
| 81 | Dynamische Teilnehmeranordnung | Implementiert | Platzwechsel gleitet (650 ms), Sprechende und Handzeichen ruecken nach vorn |
| 82 | Premium-3D-Oberfläche | Implementiert | Raumtiefe: hintere Reihen kleiner und dunkler, Kontaktschatten, Lichtkante der Buehne (2D, kein 3D-Modell) |
| 83 | Intelligent Camera Control | Implementiert | Kamera-Zoom 1-4x und Licht der Rueckkamera ueber flutter_webrtc (kein neues Paket) |
| 84 | Vier Individuelle Chat-Designs | Getestet | ChatWorldStyle: Labor (Materie), Aura (Energie), Samtbühne (Vorhang), Steinkreis (Ursprung) - eigene Farben, Ecken, Licht, Teilchen; beide Chat-Screens nutzen es |
| 85 | Premium-Chat-Oberfläche | Getestet | Gemeinsame Bausteine in lib/widgets/chat (Blase, Avatar, Leiste, Kompass); Kontrast AA per Test geprüft |
| 86 | Circular Avatar Design | Getestet | ChatAvatar: Ring im Weltton, Foto/Emoji/Initialen, Online-Punkt, 44-px-Tippfläche |
| 87 | Premium-Sprechblasen | Getestet | ChatMessageBubble: Weltform, Gruppierung, Zeit, bearbeitet, Lesehaken, Hervorheben nach Sprung |
| 88 | Dynamische Chat-Hintergründe | Getestet | ChatAtmosphereBackground: Raumfoto je Welt, Licht nach Tageszeit und Betrieb, ruhige Teilchen (aus bei "Bewegung reduzieren") |
| 89 | Floating Message Bar | Getestet | ChatFloatingBar: schwebende Glasleiste über dem Raum, Eingabe, Antwort-Zitat, Sprachstatus |
| 90 | Stimme 2.0 | Getestet | Sprachnachrichten: Tempo 1x/1,5x/2x (gemerkt), Spulen per Tippen/Ziehen, Kontrast; Senden über bestehenden Upload |
| 91 | Kamera-Integration | Getestet | Kamera im Anhang-Menü beider Chats und in privaten Räumen, Kamera-Erlaubnis wird erfragt; bestehender Bild-Upload (5 MB) |
| 92 | Multimedia-Galerie | Getestet | Chat-Kompass: Reiter Bilder (Großansicht, lange drücken = im Chat zeigen), Sprache, Links |
| 93 | Intelligente Link-Vorschau | Getestet | Worker /api/chat/link-preview mit SSRF-Schutz (nur öffentliche Ziele, IPv6-Allowlist, jede Weiterleitung neu geprüft, Bild-Host geprüft, 5 s / 256 KB), Karte mit Video/PDF/Lexikon-Kennung; node-Tests |
| 94 | Antwortdesign | Getestet | ChatReplyQuote im Zitat und über der Eingabe; Tippen springt zum Original (mit Hinweis, wenn nach 6 h gelöscht) |
| 95 | Reaktionen 2.0 | Getestet | ChatReactionsBar: sortiert, eigene hervorgehoben, lange drücken = wer hat reagiert |
| 96 | Live-Verbindung | Getestet | ChatConnectionLine unter dem Titel: Live / verbindet neu / offline mit Punkt und Text |
| 97 | Persönliche Chat-Themen | Getestet | Aussehen je Welt: Hintergrund (Welt, Bibliothek, 4 Naturorte), Schriftgröße, Helligkeit, Bewegung, kompakt; gespeichert |
| 98 | Smart Chat Navigation | Getestet | Chat-Kompass: Ganz nach oben, Erste neue, vor 1/3/5 Std., Neueste, Erwähnungen, Antworten an dich; genauer Sprung statt Schätzung |
| 99 | Professionelle Profilkarten | Getestet | Profilkarte: neuer Knopf "Privat schreiben" (öffnet Einladung in privaten Raum) |
| 100 | Private Chat-Räume | Getestet | Migration v197 + Worker /api/private/*: nur Eingeladene, die annehmen, lesen (RLS); nur Besitzer lädt ein; Sperren/Bann beachtet; Annehmen/Ablehnen; Bild + Sprache; 6-h-Löschung. Migration läuft erst nach Merge auf main |
| 101 | Einheitliches Chat-System | Implementiert | Ein Live-Chat für alle vier Welten: WeltLiveChatScreen (lib/screens/shared/welt_live_chat_screen.dart), die Welt kommt als Parameter (Raum, Farben, Texte, Profil, Avatar- und Stimmungs-Auswahl je Welt). Energie- und Materie-Chat-Screen entfernt, alle Aufrufer umgestellt; Vorhang und Ursprung bleiben dünne Hüllen. Alles aus beiden Screens drin, dazu für alle Welten: Bearbeiten wird auf dem Server gespeichert (mit Rücknahme bei Fehler), Reaktionen werden gespeichert, Tipp-Anzeige auch bei offener Tastatur, Senden-Knopf mit Ladeanzeige, keine rohen Fehlertexte. Flag sharedWeltLiveChat entfernt. Vorschaubilder test_shots/chat_einheitlich_test.dart. Getestet erst, wenn CI grün und am Handy gesehen |
| 102 | Responsive Chat Engine | Getestet | Blasenbreite nach Bildschirm (Handy 80 %, Tablet 62 %, max. 560 px), Leiste max. 760 px mittig, Schriftgröße wählbar |
| 103 | Atmosphärische Chat-Hintergründe | Getestet | Siehe 88: Licht atmet langsam, stärker bei viel Betrieb, nachts dunkler; fotoreale Raumbilder je Welt |

## Live nach TikTok-Vorbild (19.12.2026, 26 Ja, ohne Geld, ohne Battles)

| Nr | Funktion | Status | Wo |
|---|---|---|---|
| 1 | Fragerunde | Vorhanden | live_show_service, neu mit Wortfilter |
| 2 | Umfrage mit Balken | Vorhanden | Recherche-Tafel/Umfragen |
| 3 | Bis 4 Gaeste auf der Buehne | Neu | Talkshow-Modus, Regieraum |
| 4 | Danke-Gesten ohne Geldwert | Neu | Tippen auf einen Kreis, 4 Gesten, 3 s Abstand |
| 5 | Moderatoren und Wortfilter | Vorhanden + neu | Moderation vorhanden, Wortfilter in Chat und Fragen neu |
| 6 | Geplante Sendungen, Erinnerung, Countdown | Vorhanden | live_schedules, Cron-Push |
| 7 | Gemeinschaftsziel | Vorhanden | LiveGoalBar |
| 8 | Treue-Stufen | Vorhanden | live_community_service |
| 9 | Bestenliste nach Beteiligung | Vorhanden | live_community_service |
| 10 | Faktencheck-Einblendung | Neu | Leitung blendet Ergebnis fuer alle ein, mit Gegenbelegen |
| 11 | Live-Quiz | Vorhanden | LiveQuizPanel |
| 12 | Gemeinsame Meditation | Vorhanden | Gemeinsam atmen (Energie, uhrsynchron) |
| 13 | Spukort-Rundgang | Neu | Rundgang "spuk" aus hauntedPins mit Karte |
| 14 | Mythen-Karte und Zeitstrahl | Neu | Rundgaenge "mythen" und "zeit" |
| 15 | Kommentar anpinnen | Vorhanden | live_show_service |
| 16 | Willkommensgruss | Vorhanden | live_show_service |
| 17 | Weiterleitung in andere Welt | Neu | Regieraum "Alle mitnehmen", Karte "Mitkommen" |
| 18 | Live-Untertitel (kostenlos) | Vorhanden + neu | auf dem Geraet; neu Uebersetzung |
| 19 | Aufzeichnung + KI-Zusammenfassung | Teilweise | Zusammenfassung fertig; Aufzeichnung wartet auf Egress |
| 20 | Kurzclips | Blockiert | Momente werden gemerkt, Schneiden braucht Egress-Aufnahme |
| 21 | Bild-in-Bild | Vorhanden | pip_service |
| 22 | Herzen und Zuschauerzahl | Vorhanden | Doppeltippen, Zaehler oben |
| 23 | Battles | Ausgeschlossen | nicht gewuenscht |
| 24 | Ruhige Licht-Effekte | Neu | atmende Leuchtringe, Lichtkante |
| 25 | "In TikTok live gehen" | Neu | Knopf im Regieraum oeffnet TikTok |
| 26 | Mitsenden zu TikTok per Stream-Schluessel | Blockiert | Code fertig (stream/start, nur rtmp/rtmps), wartet auf Egress |

Altersgrenze und Geld-Geschenke: bewusst nicht gebaut.
