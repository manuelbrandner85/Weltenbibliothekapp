-- Videos and one article go to the world where their subject belongs:
-- Materie what happened, Vorhang who steers, Ursprung where it comes from,
-- Energie what you practise. Runs once, later changes by an admin stay.
DO $ordnung$
BEGIN
  IF EXISTS (SELECT 1 FROM public.seed_runs WHERE name = 'v300_welten_ordnung') THEN
    RETURN;
  END IF;

  IF to_regclass('public.archive_videos') IS NOT NULL THEN
    UPDATE public.archive_videos a
       SET worlds = ARRAY[v.neu], category = v.cat
      FROM (VALUES
      ('jgflGfPVCE8', 'materie', 'Geheimdienste', 'vorhang', 'Machtstrukturen'),
      ('_iQbSaMYJ2Q', 'vorhang', 'Übernatürliches', 'materie', 'UFO-Akten'),
      ('Dg9YGVaCVC0', 'vorhang', 'Machtstrukturen', 'materie', 'Zeitgeschichte'),
      ('Ip10pl3ZAdQ', 'ursprung', 'Bewusstsein', 'ursprung', 'Verborgene Religion'),
      ('SKzcTf7dL7I', 'vorhang', 'Rätsel der Welt', 'materie', 'UFO-Akten'),
      ('rkaAY1E439M', 'vorhang', 'Rätsel der Welt', 'materie', 'UFO-Akten'),
      ('IzBv3m63D4A', 'vorhang', 'Rätsel der Welt', 'materie', 'UFO-Akten'),
      ('oWOroOa3wqg', 'vorhang', 'Rätsel der Welt', 'materie', 'UFO-Akten'),
      ('70oxBpYx91A', 'vorhang', 'Rätsel der Welt', 'materie', 'UFO-Akten'),
      ('b4Gg-X8SNCA', 'vorhang', 'Rätsel der Welt', 'materie', 'UFO-Akten'),
      ('FHofukQhJfw', 'vorhang', 'Rätsel der Welt', 'materie', 'UFO-Akten'),
      ('HfGfiATC8CE', 'vorhang', 'Rätsel der Welt', 'materie', 'UFO-Akten'),
      ('QoDUfADOtng', 'vorhang', 'Rätsel der Welt', 'materie', 'UFO-Akten'),
      ('bGg_XMBMFbc', 'vorhang', 'Rätsel der Welt', 'materie', 'UFO-Akten'),
      ('aCjMV7VC2zU', 'vorhang', 'Rätsel der Welt', 'materie', 'UFO-Akten'),
      ('RX5iITVDxo8', 'vorhang', 'Rätsel der Welt', 'ursprung', 'Natur und Kosmos'),
      ('7e2vgx7WG7E', 'vorhang', 'Rätsel der Welt', 'ursprung', 'Natur und Kosmos'),
      ('RP4NBBLZE7s', 'vorhang', 'Grenzwissenschaft', 'ursprung', 'Heilkunde'),
      ('405Rr3WUQ8o', 'vorhang', 'Grenzwissenschaft', 'ursprung', 'Heilkunde'),
      ('LrsuY0RG0CE', 'vorhang', 'Grenzwissenschaft', 'ursprung', 'Heilkunde'),
      ('M8Iz9KshyhU', 'vorhang', 'Grenzwissenschaft', 'ursprung', 'Heilkunde'),
      ('GkqFBqiGRQs', 'vorhang', 'Grenzwissenschaft', 'ursprung', 'Bewusstsein'),
      ('_0UYbWiZqoM', 'ursprung', 'Bewusstsein', 'vorhang', 'Übernatürliches'),
      ('0S7iBTGcZ9A', 'ursprung', 'Bewusstsein', 'vorhang', 'Übernatürliches'),
      ('_0MVlGu0cek', 'vorhang', 'Übernatürliches', 'materie', 'UFO-Akten'),
      ('HnJVPINXRtk', 'vorhang', 'Übernatürliches', 'materie', 'UFO-Akten'),
      ('9r9BJdeoxW4', 'vorhang', 'Übernatürliches', 'materie', 'UFO-Akten'),
      ('roBlmWX6YWk', 'vorhang', 'Übernatürliches', 'materie', 'UFO-Akten'),
      ('W4dquWe4SVw', 'vorhang', 'Nahtod und Jenseits', 'ursprung', 'Bewusstsein'),
      ('OY_lctjuSqI', 'vorhang', 'Geheimbünde', 'materie', 'Zeitgeschichte'),
      ('YtbSgF2_qLA', 'vorhang', 'Medienmanipulation', 'materie', 'Geheimdienste'),
      ('dWWv8mP97ME', 'vorhang', 'Grenzwissenschaft', 'ursprung', 'Bewusstsein'),
      ('FZxxJ_uWDS8', 'vorhang', 'Grenzwissenschaft', 'ursprung', 'Bewusstsein'),
      ('Y4_3drStOTg', 'vorhang', 'Grenzwissenschaft', 'ursprung', 'Heilkunde'),
      ('jWMLL8R84lQ', 'vorhang', 'Grenzwissenschaft', 'ursprung', 'Heilkunde'),
      ('2vQAz7Dfx88', 'vorhang', 'Machtstrukturen', 'materie', 'Geheimdienste'),
      ('6MMDqe0jvv0', 'vorhang', 'Rätsel der Welt', 'materie', 'UFO-Akten'),
      ('L5l-W88a5wI', 'vorhang', 'Rätsel der Welt', 'ursprung', 'Alte Kulturen')
      ) AS v(id, alt, alt_cat, neu, cat)
     WHERE a.youtube_video_id = v.id
       AND a.worlds = ARRAY[v.alt]
       AND a.category = v.alt_cat;
  END IF;

  IF to_regclass('public.articles') IS NOT NULL THEN
    UPDATE public.articles SET world = 'vorhang'
     WHERE world = 'materie' AND title ILIKE 'MK-ULTRA:%';
  END IF;

  INSERT INTO public.seed_runs (name) VALUES ('v300_welten_ordnung');
END
$ordnung$;
