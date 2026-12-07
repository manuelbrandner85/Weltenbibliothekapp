# HANDOFF

Stand 2026-12-07. Regeln: CLAUDE.md. Niemals Geld ausgeben oder Secrets in den
Chat schreiben.

## Erledigt
- A Render, B Emojis (Icons, Tarotkarten, Kristalle)
- C Intro-Film, Weltbilder, Uebergaenge zwischen allen Welten (`tools/video/`),
  Anruf-Avatar, Bildquellen, ungenutzte Dateien entfernt
- P6 toter Code im Portal-Screen entfernt; Spirit-Tools, Gruppenanruf,
  Energie-Startseite, beide Live-Chats, Numerologie und Gematria in
  `part`-Dateien aufgeteilt
- P8 Netzwerkbilder bleiben auf dem Geraet gespeichert (`wbNetworkImage`),
  Offline-Hinweis ueber allen Screens (`WBOfflineBanner`), verstaendliche
  Fehlertexte (`wbErrorText`)
- P11 Test fuer alle Uebergangs-Dateien
- U2 Unreal in der App: nicht umsetzbar (APK-Groesse, Performance, kein
  Flutter-Embedding, kein OTA)

## Offen, braucht eine Entscheidung des Users
- App-Icon / native Splash und P12 Flutter-Upgrade: neuer Release noetig
- P11 Crash-Monitoring: Sentry-DSN vom User
- U1 Trailer auf gemieteter GPU: NICHTS ausgeben ohne ausdrueckliches Ja

## Offen, technisch
- P8: Offline zeigen manche Listen "noch keine Eintraege" statt eines Hinweises
  (z.B. Kristall-Bibliothek), nicht jeder Screen ist einzeln geprueft

## Vorschau vor dem Live-Gang
Der User sieht Bilder oder Clips, bevor etwas nach `main` geht. `test_shots/`
rendert Screens auf GitHub, die PNGs liegen danach auf dem Zweig `shots`.
