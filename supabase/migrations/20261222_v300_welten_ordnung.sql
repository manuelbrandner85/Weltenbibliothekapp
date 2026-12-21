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

  -- Videos an admin chose for a place follow the place to its new map.
  IF to_regclass('public.karten_video_wahl') IS NOT NULL THEN
    INSERT INTO public.karten_video_wahl
      (welt, ort, video_id, titel, kanal, gesetzt_von_name, updated_at)
    SELECT v.neu_welt, v.neu_ort, w.video_id, w.titel, w.kanal,
           w.gesetzt_von_name, w.updated_at
      FROM public.karten_video_wahl w
      JOIN (VALUES
      ('materie', 'Göbekli Tepe - Ältester Tempel', 'ursprung', 'Göbekli Tepe'),
      ('materie', 'Stonehenge Megalithen', 'ursprung', 'Stonehenge'),
      ('materie', 'Große Pyramide von Gizeh', 'ursprung', 'Gizeh und seine offenen Fragen'),
      ('materie', 'Nazca-Linien - Peru', 'ursprung', 'Nazca-Linien'),
      ('materie', 'Puma Punku - Bolivien', 'ursprung', 'Puma Punku'),
      ('materie', 'Osterinsel Moai - Rapa Nui', 'ursprung', 'Osterinsel'),
      ('materie', 'Bohemian Grove - Kalifornien', 'vorhang', 'Bohemian Grove'),
      ('materie', 'Skull and Bones - Yale University', 'vorhang', 'Skull & Bones'),
      ('materie', 'Bilderberg-Treffen - Verschiedene Orte', 'vorhang', 'Bilderberg-Konferenz'),
      ('materie', 'Untergang von Atlantis', 'ursprung', 'Untergang von Atlantis'),
      ('materie', 'Sumerische Zivilisation - Uruk', 'ursprung', 'Sumerische Zivilisation - Uruk'),
      ('materie', 'Exodus aus Ägypten', 'ursprung', 'Exodus aus Ägypten'),
      ('materie', 'Geburt Buddha - Lumbini', 'ursprung', 'Geburt Buddha - Lumbini'),
      ('materie', 'Kreuzigung Jesu Christi', 'ursprung', 'Kreuzigung Jesu Christi'),
      ('materie', 'Offenbarung Mohammed - Mekka', 'ursprung', 'Offenbarung Mohammed - Mekka'),
      ('ursprung', 'Roswell', 'materie', 'Roswell UFO Crash - New Mexico'),
      ('ursprung', 'Roswell Incident Site', 'materie', 'Roswell UFO Crash - New Mexico'),
      ('ursprung', 'Area 51', 'materie', 'Area 51 Gründung - Nevada'),
      ('ursprung', 'Area 51 / Groom Lake', 'materie', 'Area 51 Gründung - Nevada'),
      ('ursprung', 'AATIP, das UFO-Programm des Pentagons', 'materie', 'AATIP, das UFO-Programm des Pentagons'),
      ('ursprung', 'AATIP / AAWSAP — Pentagon UAP-Programme', 'materie', 'AATIP, das UFO-Programm des Pentagons'),
      ('ursprung', 'AARO, heutige UFO-Stelle der USA', 'materie', 'AARO, heutige UFO-Stelle der USA'),
      ('ursprung', 'AARO — All-Domain Anomaly Resolution Office', 'materie', 'AARO, heutige UFO-Stelle der USA'),
      ('ursprung', 'MUFON', 'materie', 'MUFON'),
      ('ursprung', 'MUFON HQ', 'materie', 'MUFON'),
      ('ursprung', 'Zentrum für UFO-Studien', 'materie', 'Zentrum für UFO-Studien'),
      ('ursprung', 'CUFOS — J. Allen Hynek Center', 'materie', 'Zentrum für UFO-Studien'),
      ('ursprung', 'Skinwalker-Ranch', 'materie', 'Skinwalker-Ranch'),
      ('ursprung', 'Skinwalker Ranch', 'materie', 'Skinwalker-Ranch'),
      ('ursprung', 'Wald von Rendlesham', 'materie', 'Wald von Rendlesham'),
      ('ursprung', 'Rendlesham Forest', 'materie', 'Wald von Rendlesham'),
      ('ursprung', 'Hessdalen', 'materie', 'Hessdalen'),
      ('ursprung', 'Marfa-Lichter', 'materie', 'Marfa-Lichter'),
      ('ursprung', 'Varginha', 'materie', 'Varginha'),
      ('ursprung', 'Ariel-Schule in Ruwa', 'materie', 'Ariel-Schule in Ruwa'),
      ('ursprung', 'Kecksburg', 'materie', 'Kecksburg'),
      ('ursprung', 'Westall', 'materie', 'Westall'),
      ('ursprung', 'Socorro', 'materie', 'Socorro'),
      ('ursprung', 'Shag Harbour', 'materie', 'Shag Harbour'),
      ('ursprung', 'Projekt Blue Book in Wright-Patterson', 'materie', 'Projekt Blue Book in Wright-Patterson'),
      ('ursprung', 'GEIPAN in Toulouse', 'materie', 'GEIPAN in Toulouse'),
      ('vorhang', 'Aachener Dom', 'ursprung', 'Aachener Dom'),
      ('vorhang', 'Alexander-Newski-Kathedrale in Sofia', 'ursprung', 'Alexander-Newski-Kathedrale in Sofia'),
      ('vorhang', 'Almudena-Kathedrale', 'ursprung', 'Almudena-Kathedrale'),
      ('vorhang', 'Berliner Dom', 'ursprung', 'Berliner Dom'),
      ('vorhang', 'Christ-Erlöser-Kathedrale in Moskau', 'ursprung', 'Christ-Erlöser-Kathedrale in Moskau'),
      ('vorhang', 'Dom des Heiligen Sava', 'ursprung', 'Dom des Heiligen Sava'),
      ('vorhang', 'Dom zu Florenz', 'ursprung', 'Dom zu Florenz'),
      ('vorhang', 'Dom zu Helsinki', 'ursprung', 'Dom zu Helsinki'),
      ('vorhang', 'Dom zu Mailand', 'ursprung', 'Dom zu Mailand'),
      ('vorhang', 'Dom zu Riga', 'ursprung', 'Dom zu Riga'),
      ('vorhang', 'Dom zu Roskilde', 'ursprung', 'Dom zu Roskilde'),
      ('vorhang', 'Dom zu Siena', 'ursprung', 'Dom zu Siena'),
      ('vorhang', 'Dom zu Uppsala', 'ursprung', 'Dom zu Uppsala'),
      ('vorhang', 'Entschlafenskathedrale in Moskau', 'ursprung', 'Entschlafenskathedrale in Moskau'),
      ('vorhang', 'Frauenkirche in München', 'ursprung', 'Frauenkirche in München'),
      ('vorhang', 'Grabeskirche', 'ursprung', 'Grabeskirche'),
      ('vorhang', 'Kasaner Kathedrale in Sankt Petersburg', 'ursprung', 'Kasaner Kathedrale in Sankt Petersburg'),
      ('vorhang', 'Kathedrale Bagrati', 'ursprung', 'Kathedrale Bagrati'),
      ('vorhang', 'Kathedrale Notre-Dame de Paris', 'ursprung', 'Kathedrale Notre-Dame de Paris'),
      ('vorhang', 'Kathedrale von Amiens', 'ursprung', 'Kathedrale von Amiens'),
      ('vorhang', 'Kathedrale von Barcelona', 'ursprung', 'Kathedrale von Barcelona'),
      ('vorhang', 'Kathedrale von Bourges', 'ursprung', 'Kathedrale von Bourges'),
      ('vorhang', 'Kathedrale von Burgos', 'ursprung', 'Kathedrale von Burgos'),
      ('vorhang', 'Kathedrale von Canterbury', 'ursprung', 'Kathedrale von Canterbury'),
      ('vorhang', 'Kathedrale von Durham', 'ursprung', 'Kathedrale von Durham'),
      ('vorhang', 'Kathedrale von Lincoln', 'ursprung', 'Kathedrale von Lincoln'),
      ('vorhang', 'Kathedrale von Mexiko-Stadt', 'ursprung', 'Kathedrale von Mexiko-Stadt'),
      ('vorhang', 'Kathedrale von Reims', 'ursprung', 'Kathedrale von Reims'),
      ('vorhang', 'Kathedrale von Rouen', 'ursprung', 'Kathedrale von Rouen'),
      ('vorhang', 'Kathedrale von Saint-Denis', 'ursprung', 'Kathedrale von Saint-Denis'),
      ('vorhang', 'Kathedrale von Salisbury', 'ursprung', 'Kathedrale von Salisbury'),
      ('vorhang', 'Kathedrale von San Cristóbal de La Laguna', 'ursprung', 'Kathedrale von San Cristóbal de La Laguna'),
      ('vorhang', 'Kathedrale von Sevilla', 'ursprung', 'Kathedrale von Sevilla'),
      ('vorhang', 'Kathedrale von Toledo', 'ursprung', 'Kathedrale von Toledo'),
      ('vorhang', 'Kathedrale von Tournai', 'ursprung', 'Kathedrale von Tournai'),
      ('vorhang', 'Kathedrale von Winchester', 'ursprung', 'Kathedrale von Winchester'),
      ('vorhang', 'Kölner Dom', 'ursprung', 'Kölner Dom'),
      ('vorhang', 'Lala-Mustafa-Pascha-Moschee', 'ursprung', 'Lala-Mustafa-Pascha-Moschee'),
      ('vorhang', 'Lateranbasilika', 'ursprung', 'Lateranbasilika'),
      ('vorhang', 'Markusdom', 'ursprung', 'Markusdom'),
      ('vorhang', 'Mezquita-Catedral de Córdoba', 'ursprung', 'Mezquita-Catedral de Córdoba'),
      ('vorhang', 'Nidarosdom', 'ursprung', 'Nidarosdom'),
      ('vorhang', 'Peter-und-Paul-Kathedrale in Sankt Petersburg', 'ursprung', 'Peter-und-Paul-Kathedrale in Sankt Petersburg'),
      ('vorhang', 'Selimiye-Moschee in Nikosia', 'ursprung', 'Selimiye-Moschee in Nikosia'),
      ('vorhang', 'Sophienkathedrale in Kiew', 'ursprung', 'Sophienkathedrale in Kiew'),
      ('vorhang', 'Speyerer Dom', 'ursprung', 'Speyerer Dom'),
      ('vorhang', 'St Paul’s Cathedral', 'ursprung', 'St Paul’s Cathedral'),
      ('vorhang', 'St. Patrick’s Cathedral in New York', 'ursprung', 'St. Patrick’s Cathedral in New York'),
      ('vorhang', 'St.-Stephans-Basilika in Budapest', 'ursprung', 'St.-Stephans-Basilika in Budapest'),
      ('vorhang', 'Stephansdom', 'ursprung', 'Stephansdom'),
      ('vorhang', 'Straßburger Münster', 'ursprung', 'Straßburger Münster'),
      ('vorhang', 'Territorialabtei Pannonhalma', 'ursprung', 'Territorialabtei Pannonhalma'),
      ('vorhang', 'Veitsdom', 'ursprung', 'Veitsdom'),
      ('vorhang', 'Washington National Cathedral', 'ursprung', 'Washington National Cathedral'),
      ('vorhang', 'Wawel-Kathedrale', 'ursprung', 'Wawel-Kathedrale'),
      ('vorhang', 'Westminster Abbey', 'ursprung', 'Westminster Abbey'),
      ('vorhang', 'Westminster Cathedral', 'ursprung', 'Westminster Cathedral'),
      ('vorhang', 'York Minster', 'ursprung', 'York Minster'),
      ('vorhang', 'Zagreber Dom', 'ursprung', 'Zagreber Dom'),
      ('vorhang', 'Balga', 'ursprung', 'Balga'),
      ('vorhang', 'Burg Adsel', 'ursprung', 'Burg Adsel'),
      ('vorhang', 'Burg Bütow', 'ursprung', 'Burg Bütow'),
      ('vorhang', 'Burg Gollub', 'ursprung', 'Burg Gollub'),
      ('vorhang', 'Burg Insterburg', 'ursprung', 'Burg Insterburg'),
      ('vorhang', 'Burg Labiau', 'ursprung', 'Burg Labiau'),
      ('vorhang', 'Burg Lochstedt', 'ursprung', 'Burg Lochstedt'),
      ('vorhang', 'Burg Marienwerder', 'ursprung', 'Burg Marienwerder'),
      ('vorhang', 'Burg Mewe', 'ursprung', 'Burg Mewe'),
      ('vorhang', 'Burg Osterode', 'ursprung', 'Burg Osterode'),
      ('vorhang', 'Burg Rehden', 'ursprung', 'Burg Rehden'),
      ('vorhang', 'Burg Rößel', 'ursprung', 'Burg Rößel'),
      ('vorhang', 'Burg Strasburg', 'ursprung', 'Burg Strasburg'),
      ('vorhang', 'Burg Thorn', 'ursprung', 'Burg Thorn'),
      ('vorhang', 'Königsberger Schloss', 'ursprung', 'Königsberger Schloss'),
      ('vorhang', 'Marienburg in Malbork', 'ursprung', 'Marienburg in Malbork'),
      ('vorhang', 'Memelburg', 'ursprung', 'Memelburg'),
      ('vorhang', 'Neidenburg', 'ursprung', 'Neidenburg'),
      ('vorhang', 'Ordensburg Barten', 'ursprung', 'Ordensburg Barten'),
      ('vorhang', 'Ordensburg Stuhm', 'ursprung', 'Ordensburg Stuhm')
      ) AS v(alt_welt, alt_ort, neu_welt, neu_ort)
        ON v.alt_welt = w.welt AND v.alt_ort = w.ort
    ON CONFLICT (welt, ort) DO NOTHING;
  END IF;

  -- Suggested places about UFOs belong to the map of Materie as well.
  IF to_regclass('public.karten_vorschlaege') IS NOT NULL THEN
    UPDATE public.karten_vorschlaege SET welt = 'materie'
     WHERE welt = 'ursprung' AND kategorie = 'ufo';
  END IF;

  INSERT INTO public.seed_runs (name) VALUES ('v300_welten_ordnung');
END
$ordnung$;
