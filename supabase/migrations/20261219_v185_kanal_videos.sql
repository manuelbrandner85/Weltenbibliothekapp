-- Weltenbibliothek 7.0: 28 weitere Videos aus Telegram-Kanaelen (vom Nutzer
-- am 19.12.2026 freigegeben), vorher auf Abspielbarkeit geprueft.
-- Laeuft nur EINMAL (seed_runs).

DO $seed$
BEGIN
  IF EXISTS (SELECT 1 FROM public.seed_runs WHERE name = 'v185_kanal_videos') THEN
    RETURN;
  END IF;

  INSERT INTO public.archive_videos
    (youtube_video_id, raw_title, youtube_title, thumbnail_url, category, worlds, status, created_at)
  SELECT v.id, v.topic, v.title,
         'https://i.ytimg.com/vi/' || v.id || '/hqdefault.jpg',
         v.cat, ARRAY[v.world], 'confirmed', now()
  FROM (VALUES
  ('W3jQ_ZqR_WQ', 'Schamanismus', 'Ethnologe Michael Oppitz im Gespräch über Schamanismus | Sternstunde Philosophie | SRF Kultur', 'Heilkunde', 'ursprung'),
  ('Y0t7dg3daEA', 'Heilpflanzen', 'Natürliche Entgiftung mit dem Kletten-Labkraut', 'Heilkunde', 'ursprung'),
  ('Y4pcWKqRO_0', 'Heilpflanzen', '#3 Heilpflanzen - unsere älteste Medizin', 'Heilkunde', 'ursprung'),
  ('nbcYlYQ9qQQ', 'Kräuterkunde', 'Von Kräuterhexen und Weisen Frauen', 'Heilkunde', 'ursprung'),
  ('e85JMr4njiU', 'Sternbilder', 'Der Ursprung der Sternbilder - Teil 1', 'Natur und Kosmos', 'ursprung'),
  ('VdDsDANN3Rw', 'Sternbilder', 'Der Ursprung der Sternbilder - Teil 2', 'Natur und Kosmos', 'ursprung'),
  ('q41JS87swfE', 'Sonnenfinsternis 2026', 'Einmaliges Ereignis am 12.08.2026: Größte Sonnenfinsternis in Deutschland bis 2081', 'Natur und Kosmos', 'ursprung'),
  ('QeLhhHsT3B0', 'Erdställe und Unterwelt', 'Geheime Unterwelt - Vortrag -  Dr. Heinrich Kusch & Ingrid Kusch', 'Versunkene Welten', 'ursprung'),
  ('JHtEoGzUAag', 'Erdställe und Unterwelt', 'Das Labyrinth (Erdställe in der Schweiz Folge 22)', 'Versunkene Welten', 'ursprung'),
  ('eYp9wQCzjPE', 'Erdställe und Unterwelt', 'Die geheimnisvolle Unterwelt von Wien', 'Versunkene Welten', 'ursprung'),
  ('vC7-fk8kZYo', 'Grotten von Longyou', 'Ungelöster Fall: Grotten von Longyou | Harald Lesch | Terra X', 'Versunkene Welten', 'ursprung'),
  ('WQRxHHyuP6Y', 'Teufelsmauer im Harz', '"Das Geheimnis der Teufelsmauer: Deutschlands ungelöstes Rätsel im Harz"', 'Versunkene Welten', 'ursprung'),
  ('IHOE1QhHPEQ', 'Talayot-Kultur', 'Die Talayot-Kultur 2 - Talayot von Son Fornés', 'Alte Kulturen', 'ursprung'),
  ('JUPen6hMQaA', 'Talayot-Kultur', 'Die Talayot-Kultur 1 - Talayot bei Arta', 'Alte Kulturen', 'ursprung'),
  ('vecjh-VuZRc', 'Samhain und Ahnenfest', 'Unsere Brauchtümer & Rituale: Samhain, Halloween und das Fest der Ahnen - eine uralte Tradition', 'Mythen und Götter', 'ursprung'),
  ('H0CePaZvCYY', 'Krampuslauf', 'Wenn wilde Geister wandeln - Der Krampuslauf! Ein uraltes, schamanisches Ritual', 'Mythen und Götter', 'ursprung'),
  ('9DEBXkA1KKI', 'Geomantie und Ley-Linien', 'GEOMANTIE  UND LEY-LINIEN - ORTE DER ENERGIEN | Stefan Brönnle im Talk | 0X1 Podcast Eps.11', 'Energiearbeit', 'energie'),
  ('JMeEexouYSo', 'Radiästhesie', 'RADIÄSTHESIE & WÜNSCHELRUTE – Können Wasseradern wirklich gefunden werden? | Stefan Brönnle', 'Energiearbeit', 'energie'),
  ('Iy4-ac5lJh8', 'Kybalion', 'Die Wahrheit über das Kybalion', 'Hermetik', 'energie'),
  ('E1DGshih-G0', 'Alchemie', 'Die verborgene Wahrheit der Alchemie', 'Hermetik', 'energie'),
  ('yIN-hhKmz-k', 'Ägyptische Mysterien', 'Die Wahrheit über die Ägyptischen Mysterien', 'Hermetik', 'energie'),
  ('cOZVvOpThDw', 'Rosenkreuzer', 'Was ist das Ziel des Rosenkreuzer Ordens?', 'Geheimbünde', 'vorhang'),
  ('J9IV0z4s5LE', 'Nahtoderfahrungen', 'MIT EINEM FUß IM JENSEITS - Doku über Nahtoderfahrungen', 'Nahtod und Jenseits', 'vorhang'),
  ('W4dquWe4SVw', 'Bewusstsein ohne Gehirn', 'Geheimnisse des Bewusstseins II | Bewusstsein ohne Gehirn • Dokumentation', 'Nahtod und Jenseits', 'vorhang'),
  ('vZNCssRdFYc', 'Jenseitskontakte', 'Streitfrage: Jenseitskontakte – mit Toten sprechen? | Sternstunde Religion | SRF Kultur', 'Nahtod und Jenseits', 'vorhang'),
  ('PWfQd8C3cfI', 'Nachtodkontakte', 'Bernard Jakoby – Nachtodkontakte, wie Verstorbene mit Hinterbliebenen kommunizieren', 'Nahtod und Jenseits', 'vorhang'),
  ('A1GTag3UeHI', 'Geschäft mit Blutplasma', 'Das Geschäft mit dem Blut - ARTE DOKU 2017', 'Konzerne und Lobby', 'materie'),
  ('rG-9rdWk3mA', 'Edison gegen Tesla', 'Geniale Rivalen: Elektrizität - Edison gegen Tesla (DOKU | DEUTSCH | HD)', 'Geheime Technologien', 'materie')
  ) AS v(id, topic, title, cat, world)
  WHERE NOT EXISTS (
    SELECT 1 FROM public.archive_videos a WHERE a.youtube_video_id = v.id
  );

  INSERT INTO public.seed_runs (name) VALUES ('v185_kanal_videos');
END
$seed$;
