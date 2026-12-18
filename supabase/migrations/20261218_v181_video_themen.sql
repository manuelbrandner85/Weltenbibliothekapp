-- Weltenbibliothek 7.0: alte Videos mit falscher oder leerer Themengruppe
-- (z. B. "Video") in die Gruppen der Welten einordnen. Laeuft nur einmal
-- (seed_runs), damit spaetere Aenderungen im Admin-Bereich bleiben.
DO $fix$
BEGIN
  IF EXISTS (SELECT 1 FROM public.seed_runs WHERE name = 'v181_video_themen') THEN
    RETURN;
  END IF;

  -- Der Fall der Kabale: Machtstrukturen hinter den Kulissen -> Vorhang
  UPDATE public.archive_videos
     SET category = 'Machtstrukturen', worlds = ARRAY['vorhang'],
         raw_title = 'Der Fall der Kabale'
   WHERE youtube_video_id = 'BRbCL5-OD5o';

  -- Seele (Feynman) und Quantenbewusstsein -> Bewusstsein
  UPDATE public.archive_videos SET category = 'Bewusstsein'
   WHERE youtube_video_id IN ('qazqfdMOot0', 'CITUaX9jAyk');

  -- Reichtum der Kirche -> Machtstrukturen
  UPDATE public.archive_videos SET category = 'Machtstrukturen'
   WHERE youtube_video_id = '220LM3-ijZE';

  INSERT INTO public.seed_runs (name) VALUES ('v181_video_themen');
END
$fix$;
