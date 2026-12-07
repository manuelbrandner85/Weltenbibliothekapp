# Handoff: 3D / Fotorealismus-Upgrade (Stand 2026-12-07)

Fortsetzung einer Cloud-Sitzung auf dem lokalen PC (mit GPU).
Branch: `claude/happy-einstein-as10u4` -- vor dem Start `git pull`.
Regeln: siehe `CLAUDE.md` (ASCII-Commit-Texte, `flutter analyze` = 0 Errors,
`dart format`, keine Named Record Types, Build-Nummer nicht anfassen,
Shorebird-Patch-kompatibel, deutsche UI-Texte). Niemals Geld ausgeben oder
Secrets in den Chat schreiben/ausgeben.

## Ziel des Users

Die ganze App soll mit Blender / FreeCAD (und ggf. Unreal) fotorealistisch
werden: jedes Karten-Emoji ein echtes Render-Bild, Intro, Hintergruende,
3D-Objekte. Hintergruende sollen ihr Motiv BEHALTEN (nur echte Physik-Ebenen
darueber, Effekte dezent -- User wollte "etwas weniger").

## Bereits fertig (auf dem Branch)

- Pipeline: `tools/blender/` (`wb_common.py`, `photoreal.py`, `pack_atlas.py`,
  `fetch_assets.sh` laedt Texturen/HDRIs nach `tools/blender/_cache`),
  FreeCAD: `tools/freecad/sacred_geometry.py`.
- Widgets: `WBTurntable` / `WBTurntableStage` (Sprite-Atlas-Drehansicht),
  `WBRemoteAsset` (Bundle oder Download von Cloudflare Pages),
  `WBEmojiIcon` (Render statt Emoji, Fallback Emoji) + generierte Map
  `lib/widgets/wb/wb_emoji_art_map.dart` (`python3 tools/blender/icons.py --dart`).
- 61 Icons in `assets/images/icons3d/` (Builder in `tools/blender/icons.py`),
  eingebaut in: Spirit-Grid, `wb_action_tile.dart`, `learning_module_card.dart`,
  Energie-Home (Mond-, Tarot-, Reading-Karten), `today_for_you_panel.dart`,
  Materie-Raum-Chips.
- Turntables: `orb_*` (4 Welten), `globe_materie`, `chakra_body`,
  20x `crystal_*`.
- Splash: Welt-Orbs sind jetzt die gerenderten Kugeln.
- Hintergruende `assets/backdrops/*.webp`: Original + Partikel-Simulation,
  Lichtstrahlen, DOF, Bloom (`prep_backdrops.py` + `backdrop_layers.py`).

## OFFEN -- bitte alles abarbeiten

### A. Rendern (GPU nutzen)
1. GPU aktivieren: in `wb_common.reset_scene()` Cycles device GPU
   (OptiX bei Nvidia, HIP bei AMD) + Preferences compute_device_type setzen.
2. Heilige Geometrie: FreeCAD-STLs erzeugen (`OUT_DIR=... freecadcmd
   tools/freecad/sacred_geometry.py`), dann `sacred_turntables.py`
   (36 Frames, 360px, 48 Samples) -> `pack_atlas.py` ->
   `assets/models/turntables/sacred_<name>.webp` (6 Spalten). Namen:
   tetrahedron, cube, octahedron, icosahedron, dodecahedron, merkaba,
   metatron, flower_of_life, torus. Werden bereits referenziert
   (`animated_sacred_geometry_screen.dart`, `ursprung_home_tab.dart`,
   `wb_3d_showcase_screen.dart`).
3. Kleinigkeiten: Amethyst-Kristall oben leicht abgeschnitten
   (`crystals.py`, Kamera/Pivot); Vorhang-Hintergrund zeigt ein paar
   dunkle Staubpunkte (Staub heller/kleiner).

### B. Restliche Emojis durch Renders ersetzen
Inventar (Zeilennummern koennen leicht verschoben sein):
- Noch ohne Render: Tarot Major Arcana (22) + Minor (56) -> echte
  Tarotkarten-Renders; Chakra-Kreise (rot/orange/gelb/gruen/blau/indigo/
  violett); Achievements (`achievements_screen.dart`, `models/achievement.dart`,
  `data/achievement_data.dart`); Krafttiere (`shamanic_journey_tool_screen.dart`);
  Heilige Symbole (`sacred_symbols_screen.dart`); Planeten/Tierkreis
  (`planetary_transit_screen.dart`, `birth_chart_360_screen.dart`);
  Runen-Steine (`runes_oracle_screen.dart`); I-Ging-Muenzen; Mondphasen
  (`moon_calendar_tool_screen.dart`); Kristall-Emojis in
  `data/crystal_library.dart` (71) -> vorhandene `crystal_*`-Atlanten nutzen.
- Noch nicht umgestellte Stellen (Text(emoji) -> WBEmojiIcon):
  `tarot_oracle_screen.dart` Kartenface + Rueckseite, `tarot_lexicon_screen.dart`,
  `tarot_spreads_screen.dart`, `achievements_screen.dart`,
  `chakra_hub_screen.dart`, Live-Chat-Raeume aller Welten,
  Map-Chips `vorhang_map_tab.dart` / `ursprung_map_tab.dart`,
  `easter_egg_sheet.dart`, `global_profile_dashboard.dart`,
  Avatar-Orbs (`avatarEmoji`).
- Schwache Icons verbessern: hamsa, butterfly, masks (wirken kuenstlich).
- Doppelte Emojis im Spirit-Grid (z.B. drei Tools mit gleichem Emoji)
  -> optional pro Tool-Titel eigenes Render.
- Danach: `python3 tools/blender/icons.py --dart > lib/widgets/wb/wb_emoji_art_map.dart`.

### C. Weitere Grafik
- Lade-Hintergruende `assets/images/world_*.webp` und
  `assets/images/portal_ambient_fallback.webp` mit derselben Methode
  (Original behalten + Physik-Ebenen) aufwerten.
- B5 Intro-Film: `assets/videos/weltenbibliothek_intro.mp4` ist ungenutzt;
  fotorealistischen Intro-Film rendern (mit GPU moeglich) oder Datei entfernen.
- Ungenutzte Assets pruefen/entfernen: `intro_splash.jpg`,
  `intro_weltenbibliothek_original.webp`, `portal_background.jpg`,
  `portal_cinema_symbols.jpg`, `portal_energy_vortex.webp`.
- B2 LiveKit-Avatar: gerenderte Sprites (idle/sprechend) anzeigen,
  wenn die Kamera aus ist.
- App-Icon / native Splash: nur mit neuem Release -> vorher User fragen.
- Quellenangabe in der App ergaenzen (z.B. Einstellungen/Quellen):
  "Erdtexturen: Solar System Scope (CC BY 4.0), basierend auf NASA-Daten".
  HDRIs von Poly Haven sind CC0.

### D. Unreal
- U1 Trailer auf gemieteter GPU: nur Preis einholen und dem User zur
  Freigabe vorlegen, NICHTS ausgeben ohne ausdrueckliches Ja.
- U2 Unreal in der App: nicht umsetzbar (APK-Groesse, Performance,
  kein Flutter-Embedding, kein OTA) -- dem User begruendet erklaeren.

### E. Fruehere offene Phasen
- P6 riesige Screens aufteilen, toten Code in `portal_home_screen.dart` entfernen.
- P8 Performance: Caching, Lazy-Load, Offline.
- P11 Tests + Crash-Monitoring (Sentry-DSN muss der User liefern).
- P12 Flutter-Upgrade (braucht neuen Release -> User fragen).

## Abschluss
1. `dart format .` und `flutter analyze` (0 Errors).
2. Commit (ASCII, mit "[OK] Patch-kompatibel" bzw. "[!] Neuer Release noetig")
   und `git push` auf `claude/happy-einstein-as10u4`.
3. PR auf `main` erstellen und squash-mergen (vom User freigegebener Ablauf).
4. `git status` sauber -> dem User bestaetigen.
5. Diese Datei am Ende loeschen oder aktualisieren.
