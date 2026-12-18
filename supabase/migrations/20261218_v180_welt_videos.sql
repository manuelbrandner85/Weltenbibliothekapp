-- Weltenbibliothek 7.0: 106 Videos fuer die vier Welten (vom Nutzer am
-- 18.12.2026 freigegeben). Je Welt in Themengruppen (category), das Thema
-- steht in raw_title und ist suchbar.
--
-- Laeuft nur EINMAL: apply_migrations fuehrt jede Datei bei jedem Push erneut
-- aus. Die Merktabelle seed_runs verhindert, dass im Admin-Bereich geloeschte
-- Videos wiederkommen.

CREATE TABLE IF NOT EXISTS public.seed_runs (
  name   text PRIMARY KEY,
  ran_at timestamptz NOT NULL DEFAULT now()
);
ALTER TABLE public.seed_runs ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.seed_runs FROM anon, authenticated;

DO $seed$
BEGIN
  IF EXISTS (SELECT 1 FROM public.seed_runs WHERE name = 'v180_welt_videos') THEN
    RETURN;
  END IF;

  INSERT INTO public.archive_videos
    (youtube_video_id, raw_title, youtube_title, thumbnail_url, category, worlds, status, created_at)
  SELECT v.id, v.topic, v.title,
         'https://i.ytimg.com/vi/' || v.id || '/hqdefault.jpg',
         v.cat, ARRAY[v.world], 'confirmed', now()
  FROM (VALUES
  ('uCaHQkoaaSo', 'Finanzkrise 2008', 'Von Geldgier und faulen Krediten: Wie kam es zur Finanzkrise von 2008? | ZDFinfo Doku', 'Geld und Finanzen', 'materie'),
  ('93ArQu7Ql4k', 'Zentralbanken', 'Hinter den Kulissen der Europäischen Zentralbank | Galileo | ProSieben', 'Geld und Finanzen', 'materie'),
  ('5a_rZrQvnX0', 'Lobbyismus', 'Europa in der Korruptionskrise | Doku HD Reupload | ARTE', 'Konzerne und Lobby', 'materie'),
  ('z9MJzXKpTIs', 'BlackRock', 'BlackRock - Die unheimliche Macht eines Finanzkonzerns - Doku', 'Geld und Finanzen', 'materie'),
  ('F8Uchj6gYDY', 'Wirecard', 'Wirecard-Boss auf der Flucht: Marsaleks neues Leben in Russland | ZDFinfo Doku', 'Geld und Finanzen', 'materie'),
  ('CBN4fbs3Ac8', 'Pharmaindustrie', 'Milliardengeschäft Schmerzpillen | DW Deutsch', 'Konzerne und Lobby', 'materie'),
  ('Bwb7Qp72Bjo', 'Nikola Tesla', 'Erfinder Nikola Tesla - Das betrogene Genie | Terra X', 'Geheime Technologien', 'materie'),
  ('FOyYJaSsx0w', 'Snowden und NSA', 'Die WAHRHEIT über EDWARD SNOWDEN | DOKU 2019 HD **NEU**', 'Geheimdienste', 'materie'),
  ('qd6ByMgazpk', 'Panama Papers', 'PanamaPapers – Im Schattenreich der Offshorefirmen', 'Geld und Finanzen', 'materie'),
  ('nB5aIVDVlcc', 'Treuhand', 'Das Erbe der Treuhand - Wut und Wirklichkeit Doku (2019)', 'Zeitgeschichte', 'materie'),
  ('CUNS5g9M_Q4', 'Area 51', 'Was verbirgt die US-Airforce in Area 51 | Terra X', 'Geheimdienste', 'materie'),
  ('T5M65wu515Y', 'Seltene Erden', 'Seltene Erden: China beherrscht den Markt und drosselt den Export', 'Konzerne und Lobby', 'materie'),
  ('tCd_t9dGr74', 'Datenhandel', 'Die Wahrheit über Google, Amazon, Facebook: So gefährlich sind sie wirklich | ZDFinfo Doku', 'Konzerne und Lobby', 'materie'),
  ('ZQZE9IMG4uA', 'Rüstungsindustrie', 'Deutschlands Rüstungsboom im Schatten der Geschichte | Mapped Out', 'Konzerne und Lobby', 'materie'),
  ('JvbRjwQC8c0', 'Inflation', 'Angst vor Inflation - Money | Doku HD | ARTE', 'Geld und Finanzen', 'materie'),
  ('CdgqXQff75M', 'Ölindustrie', 'Die geheimen Machenschaften der Ölindustrie | DW Deutsch', 'Konzerne und Lobby', 'materie'),
  ('DRVptF3MG4g', 'Watergate', 'Akte Richard Nixon - Die Watergate-Affäre [Doku]', 'Geheimdienste', 'materie'),
  ('jgflGfPVCE8', 'Operation Gladio', 'Operation Gladio - Geheime NATO Truppen im Kalten Krieg - Doku HD', 'Geheimdienste', 'materie'),
  ('gicS_2VdBXY', 'Kalter Krieg', 'Atombombe und Kalter Krieg: Von Hiroshima bis Kuba | ZDFinfo Doku', 'Geheimdienste', 'materie'),
  ('NJkssA2DzWg', 'Glyphosat und Monsanto', 'Bayer Monsanto - Eine Fusion mit Folgen | WDR Doku', 'Konzerne und Lobby', 'materie'),
  ('61-qkS_FM7k', 'Geldschöpfung – Goldschmied Fabian', 'Goldschmied Fabian - Gib mir die Welt plus 5 Prozent', 'Geld und Finanzen', 'materie'),
  ('KaZwUlskZhM', 'Hutchinson-Effekt', 'Der Hutchinson-Effekt DEUTSCH Reupload 2020', 'Geheime Technologien', 'materie'),
  ('R4h_yiDIuQE', 'Viktor Schauberger', 'Viktor Schauberger: Das Geheimnis der Wasserwirbel und die verborgene Kraft der Natur (Doku, 2008)', 'Geheime Technologien', 'materie'),
  ('WYMFLZ7YFBU', 'Titanic', 'Die unsinkbare Titanic - Ein Jahrhundert-Mythos (Doku)', 'Zeitgeschichte', 'materie'),
  ('jQY2s9PuQjY', 'Bernays und Propaganda', 'TOP-DOKU! Edward Bernays und die Wissenschaft der Meinungsmache - Arte-Doku über Propaganda', 'Medienmanipulation', 'vorhang'),
  ('NVCsSu_X9Lg', 'Illuminaten', 'Verschwörung? Das Geheimnis der Freimaurer und Illuminaten | Terra X', 'Geheimbünde', 'vorhang'),
  ('BxHxvsG0m2E', 'Tempelritter', 'Die Tempelritter: Was machte ihren Orden so außergewöhnlich mächtig? | Ganze Doku', 'Geheimbünde', 'vorhang'),
  ('DJetSscAYP8', 'Rosenkreuzer', 'Das Rosenkreuzertum – Andreas Neider', 'Geheimbünde', 'vorhang'),
  ('pOGO-JByT5c', 'Körpersprache', 'Körpersprache: Ich sehe, was du fühlst | Terra Xplore mit Geowissenschaftlerin Thora Schubert', 'Machtpsychologie', 'vorhang'),
  ('wnLKiUcdVG8', 'Gaslighting', 'Gaslighting erkennen: 5 Anzeichen, dass Sie manipuliert werden!', 'Machtpsychologie', 'vorhang'),
  ('Irdf_pmVpYU', 'Skull and Bones', 'Skull and Bones - Die mächtigste Bruderschaft der Welt | Galileo |  ProSieben', 'Geheimbünde', 'vorhang'),
  ('54biPvtVp5s', 'Nahtoderfahrungen', 'Nahtod Erfahrungen | Doku deutsch | [2020]', 'Übernatürliches', 'vorhang'),
  ('_iQbSaMYJ2Q', 'UFO-Akten', 'Die UFO Akten des Pentagons (UFO/Alien/Doku/Deutsch/2021/Neu)', 'Übernatürliches', 'vorhang'),
  ('g3c0XATFhdA', 'Kryptozoologie', 'Rätselhafte Ungeheuer | Kryptozoologie Dokumentation ZDF', 'Übernatürliches', 'vorhang'),
  ('2EXeFgdC0MY', 'Milgram-Experiment', 'Das Milgram-Experiment: Würdest du gehorchen? | Brain Projects | Terra Xplore mit Leon Windscheid', 'Machtpsychologie', 'vorhang'),
  ('tC1Q4GN6UYU', 'Neuromarketing', 'Neuromarketing – wie uns Werbung manipuliert', 'Medienmanipulation', 'vorhang'),
  ('TIEpk97dJrE', 'Vatikanisches Archiv', 'Geheimarchiv des Vatikans geöffnet: Papst Pius XII. und der Holocaust | Terra X', 'Machtstrukturen', 'vorhang'),
  ('Z--C-NDjx2c', 'Spukorte', 'Hier spukt es wirklich? Die unheimlichsten Poltergeister | Crime Time Doku SPECIAL', 'Übernatürliches', 'vorhang'),
  ('dv_5tHdZcF8', 'Social-Media-Manipulation', 'Manipulation: Wie uns soziale Medien beeinflussen | Quarks', 'Medienmanipulation', 'vorhang'),
  ('zCrbnmx_2wA', 'Freimaurer', 'Hinter verschlossenen Türen: Ein Experte beantwortet die spannendsten Fragen zu den Freimaurern', 'Geheimbünde', 'vorhang'),
  ('G_Z1IjGshoQ', 'Gehirnwäsche und Massenlenkung', 'Ist Gehirnwäsche möglich? | 42 - Die Antwort auf fast alles | ARTE', 'Machtpsychologie', 'vorhang'),
  ('VC0OhxJTVKo', 'Out of Shadows', 'HD Out of Shadows komplette Dokumentation in deutsch', 'Medienmanipulation', 'vorhang'),
  ('Dg9YGVaCVC0', 'Henry Kissinger', 'Angeklagt Henry Kissinger Doku 2002 (ARTE)', 'Machtstrukturen', 'vorhang'),
  ('uS8oot-j1wo', 'Hellsehen und Medialität', 'TV Interview: ‪VON BERUF HELLSEHER – Der Weg zur eigenen Medialität‬‏', 'Übernatürliches', 'vorhang'),
  ('iy9Dpimk2PI', 'Geheimbünde', 'Geschichte der Geheimbünde | Illuminati und Freimaurer', 'Geheimbünde', 'vorhang'),
  ('xyCfjCLGyYI', 'Maya', 'Geheimnisvolle Maya – Söhne der Sonne | Ganze Folge Terra X', 'Alte Kulturen', 'ursprung'),
  ('hM84QJBSUyM', 'Pyramiden von Gizeh', 'Die Wahrheit über die Pyramiden: Wie bauten sie das Weltwunder WIRKLICH? | Doku', 'Alte Kulturen', 'ursprung'),
  ('35WRK5Nb7z8', 'Göbekli Tepe', 'Göbekli Tepe: Jenseits von Eden – Lifestyle in der Steinzeit (Arte - 2003)', 'Alte Kulturen', 'ursprung'),
  ('myCgrYr5WG4', 'Sumerer', 'Mesopotamien - Wiege der Zivilisation (Dokumentation, 109 Minuten) komplett', 'Alte Kulturen', 'ursprung'),
  ('S5N8zi8eKfQ', 'Versunkene Welten', 'Mythos Atlantis: Die versunkene Stadt – Wahrheit oder Legende? [DOKU]', 'Versunkene Welten', 'ursprung'),
  ('-R6R3L6nGWQ', 'Stonehenge', 'Die Erbauer von Stonehenge | Abenteuer Archäologie Reupload | ARTE', 'Alte Kulturen', 'ursprung'),
  ('Vo-Juj5iwrc', 'Kelten', 'Die Kelten: Europas vergessene Macht | Ganze Folge Terra X', 'Alte Kulturen', 'ursprung'),
  ('01Bd-JD_lc8', 'Indus-Kultur', 'Geheimnis am Indus-Die antike Stadt Mohenjo Daro', 'Alte Kulturen', 'ursprung'),
  ('BzkkFM97K-s', 'Osterinsel', 'OSTERINSEL: MOAI-MYSTERIUM GELÖST? Rapa Nui - Forscher entlarven jahrhundertealten Irrglauben | DOKU', 'Alte Kulturen', 'ursprung'),
  ('BkYVZGxcstk', 'Angkor Wat', 'Angkor Wat – Land der Götter (Teil 1, Dokumentation Deutsch, HD, Doku Deutsch, Kambodscha, Tempel)', 'Alte Kulturen', 'ursprung'),
  ('em4MkuaZ1qc', 'Schamanismus', 'Steinzeit-Geheimnis – Das Grab der Schamanin | Terra X', 'Heilkunde', 'ursprung'),
  ('getWamvZG14', 'Traditionelle Chinesische Medizin', 'Qi - Auf den Spuren Chinesischer Heilkunst (ganze Dokumentation)', 'Heilkunde', 'ursprung'),
  ('IsLFiVxvyIk', 'Hildegard von Bingen', 'Die Deutschen: Hildegard von Bingen | Ganze Folge Terra X', 'Heilkunde', 'ursprung'),
  ('OcKFWltIHUg', 'Neandertaler', 'Neandertaler: Der STÄRKSTE Mensch, bewiesen am OBERARM | Ganze Dokumentation', 'Natur und Kosmos', 'ursprung'),
  ('fOZkmUawAm0', 'Entstehung des Lebens', 'Planet Erde - Die Macht des Lebens | Doku HD | ARTE', 'Natur und Kosmos', 'ursprung'),
  ('wXgvxooJaPE', 'Sprache der Bäume', 'Unsere Wälder (1/3): Die Sprache der Bäume | Ganze Folge Terra X', 'Natur und Kosmos', 'ursprung'),
  ('w0mFrfLI5FU', 'Tiefsee', 'Marianengraben – Wo Die Überlebensfähigsten Lebewesen Der Erde Existieren | Tierdokumentation', 'Natur und Kosmos', 'ursprung'),
  ('_TcBToMoMLo', 'Urknall und Kosmos', 'Gab es den Urknall wirklich – und wenn ja, wie viele? | Terra X Lesch & Co', 'Natur und Kosmos', 'ursprung'),
  ('Nvs6eiJlry0', 'Inka', 'Die heilige Geografie der Inka | Abenteuer Archäologie Reupload | ARTE', 'Alte Kulturen', 'ursprung'),
  ('W8l8cu1okaI', 'Aborigines Traumzeit', 'Die wahre Geschichte von Australiens Ureinwohnern', 'Alte Kulturen', 'ursprung'),
  ('gNZJ0UhrvQg', 'Germanen und Vorzeit', 'Deutschland vor Kelten und Germanen | Geschichte der Deutschen – Teil 1 I Terra X [Ganze Doku]', 'Alte Kulturen', 'ursprung'),
  ('hj2vwwIQ-4E', 'Nazca-Linien', 'Die ungelösten Rätsel der Nazca-Linien | Harald Lesch', 'Alte Kulturen', 'ursprung'),
  ('PjX57NCo7MI', 'Himmelsscheibe von Nebra', 'Herr der Himmelsscheibe - Der Jahrtausendfund von Nebra (Doku ZDF 2007)', 'Alte Kulturen', 'ursprung'),
  ('W1IQILivtcQ', 'Hohle Erde – Olaf Jansen', '1829 ~*~ Reise in die Innere Erde {Hörbuch} ~*~ Kapitel 1|Olaf Jansen´s Geschichte|Die Stadt Asgard', 'Versunkene Welten', 'ursprung'),
  ('hUWiIGiufgs', 'Bock Saga', 'Bock Saga   zweiter Teil der finnischen Familiengeschichte von Ior Bock', 'Versunkene Welten', 'ursprung'),
  ('L8XEZGD-c2M', 'DMT – Das Geistesmolekül', 'DMT   Das Geistes Molekül Doku Deutsch', 'Bewusstsein', 'ursprung'),
  ('Ip10pl3ZAdQ', 'Grabtuch von Turin', 'Das Grabtuch von Turin, ein Mysterium | Doku HD | ARTE', 'Bewusstsein', 'ursprung'),
  ('Y8o5fQiptKs', 'Leben wir in einer Simulation?', 'Leben wir in einer Simulation? | 42 - Die Antwort auf fast alles | ARTE', 'Bewusstsein', 'ursprung'),
  ('dBFihT_xvLs', 'Tutanchamun', 'Tut Anch Amun   Der goldene Pharao Doku', 'Alte Kulturen', 'ursprung'),
  ('Pq8A-DiPH2Q', 'Geführte Meditation', 'Tiefenentspannung in nur 20 Minuten ✨ Geführte Meditation', 'Meditation', 'energie'),
  ('Chp4gHGTVa8', 'Achtsamkeit', 'Sorgen loslassen | Kopf frei bekommen | Flow erzeugen | Vera F. Birkenbihl  Meditation & Achtsamkeit', 'Innere Arbeit', 'energie'),
  ('rsX-zpJ0W1I', 'Chakren', 'Chakra Meditation  - Alle 7 Chakren öffnen', 'Energiearbeit', 'energie'),
  ('98XyXBHAB9Q', 'Atemübung', 'Die 4-7-8 Atemtechnik: Geführte Übung zum Mitmachen', 'Atem und Bewegung', 'energie'),
  ('AOVvZcAswsE', 'Yoga Nidra', 'Yoga Nidra | Tiefenentspannung & Stressabbau', 'Atem und Bewegung', 'energie'),
  ('whPUINS7F1Q', 'Qigong', 'Tägliche Qi Gong–Routine: Fühle dich wieder stark', 'Atem und Bewegung', 'energie'),
  ('KnfNEVb2aMQ', 'Klangschalen', 'Klangschalen-Meditation für Heilung & innere Balance', 'Klang und Frequenzen', 'energie'),
  ('vGovj12FpnE', '432 Hz', 'Stillness Meditation 🧘 432 Hz | 1 hour handpan music | Malte Marten', 'Klang und Frequenzen', 'energie'),
  ('pm5dOIxX8OE', 'Solfeggio-Frequenzen', '528hz Healing Meditation | 1 hour handpan music | Malte Marten', 'Klang und Frequenzen', 'energie'),
  ('XmM1n7QvJhQ', 'Schamanische Reise', 'Geführte schamanische Reise (Trommelreise)', 'Klang und Frequenzen', 'energie'),
  ('Am6GW96JAMA', 'Mantra', 'Der Klang des Universums - Starke Heilwirkung - OM Mantra Meditation (+ 7 Hz Theta-Wellen)', 'Klang und Frequenzen', 'energie'),
  ('dg1w1HQ4EBE', 'Tai Chi', '15 Minuten Tai Chi jeden Tag: Für eine robuste Gesundheit & Unabhängigkeit im Alter', 'Atem und Bewegung', 'energie'),
  ('SWgU6-Gj6RE', 'Bodyscan', 'Bodyscan Meditation | 20 Minuten | Entspannung & Stressabbau', 'Meditation', 'energie'),
  ('ja0tAF2-sDw', 'Visualisierung', 'Geführte Meditation, um jetzt Deine ideale Zukunft zu kreieren | Visualisierung', 'Meditation', 'energie'),
  ('n4S-tu5bu7A', 'Dankbarkeit', 'Dein tägliches Abendritual für Dankbarkeit & Zufriedenheit I Meditation', 'Meditation', 'energie'),
  ('vatjAmmX3Gk', 'Selbstliebe', 'Geführte Einschlafmeditation - Selbstliebe - Meditation für ein glückliches Leben', 'Meditation', 'energie'),
  ('tiCrM0MLbOg', 'Schattenarbeit', 'Carl Jung Schattenarbeit: „Mach das 30 Tage lang, du wirst nicht wiederzuerkennen sein“', 'Innere Arbeit', 'energie'),
  ('Q3tgvZwUlsI', 'Luzides Träumen', 'Hypnose für Luzides Träumen & SOFORT einschlafen (sehr effektiv!)', 'Innere Arbeit', 'energie'),
  ('fXjRD6docss', 'Reiki', 'Deine erste Reiki-Behandlung - Was erwartet dich wirklich...💫', 'Energiearbeit', 'energie'),
  ('oyB_bYaRhHk', 'Waldbaden', 'Wald als Therapeut: Waldbaden mit dem Schmidt Max | freizeit | Doku | BR', 'Atem und Bewegung', 'energie'),
  ('U6W6I7qwY_E', 'Einschlafmeditation', 'Schnell & tief schlafen I Finde Ruhe & Frieden in dir I Meditation I Hypnose', 'Meditation', 'energie'),
  ('uR1W2TzN4x4', 'Kundalini-Yoga', '15 MIN Kundalini Yoga | Aktiviere deine Chakren', 'Atem und Bewegung', 'energie'),
  ('SA-1jgpk4z8', 'Smaragdtafeln des Thot', 'Die Smaragdtafeln von Thoth, dem Atlanter', 'Innere Arbeit', 'energie'),
  ('ePdnPF5bfgw', 'Quanten-Kommunikation und Aura', 'Wie du deine Aura in weniger als 15 Minuten vollkommen veränderst', 'Energiearbeit', 'energie'),
  ('f_VIC_4LYQo', 'Meditation: spirituelle Führer treffen', 'Tiefschlaf Meditation zur Begegnung mit Deinen Geistführern 🕊️ Geführte Schlaf-Hypnose', 'Meditation', 'energie'),
  ('cnMUAmEpzsI', 'HAARP und Wetterkontrolle', 'HAARP und MK ULTRA 2012   Wie uns Frequenzwellen kontrollieren können Doku Deutsch', 'Geheime Technologien', 'materie'),
  ('7P1yvPjetsM', 'Cum-Ex', 'Eine Staatsanwältin kämpft gegen Steuerraub | WDR Doku', 'Geld und Finanzen', 'materie'),
  ('ROWXCR-_Ylg', 'Das Sirius-Rätsel', 'Das Sirius-Rätsel - Andreas von Retyi', 'Versunkene Welten', 'ursprung'),
  ('_f_LfXWYhb4', 'Azteken', 'Die Azteken – 5 erstaunliche Fakten | Terra X', 'Alte Kulturen', 'ursprung'),
  ('rRYtCbXkyxw', 'Globalisierung', 'Globalisierung: So abhängig ist Deutschland | ZDF-Doku', 'Konzerne und Lobby', 'materie'),
  ('LFdA-ubZtRE', 'Bruce Lipton – Biologie des Glaubens', 'So programmierst Du deine DNA um! (Bruce Lipton Vortrag, deutsch)', 'Innere Arbeit', 'energie'),
  ('8I9yyuL1sSw', 'Bewusstsein und Intelligenz', 'MEGA Doku: Bewusstsein oder Intelligenz? Das große Rätsel um unser Gehirn', 'Bewusstsein', 'ursprung')
  ) AS v(id, topic, title, cat, world)
  WHERE NOT EXISTS (
    SELECT 1 FROM public.archive_videos a WHERE a.youtube_video_id = v.id
  );

  INSERT INTO public.seed_runs (name) VALUES ('v180_welt_videos');
END
$seed$;
