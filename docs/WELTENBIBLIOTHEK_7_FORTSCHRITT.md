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
