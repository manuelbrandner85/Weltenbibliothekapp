-- v162: counselling centres of the states in lesson V-32. Written once
-- (public.lektion_stand), so later edits in the workshop are kept.
DO $mig$
BEGIN
  IF EXISTS (SELECT 1 FROM public.lektion_stand WHERE key = 'v162:V-32') THEN RETURN; END IF;

  UPDATE public.vorhang_modules SET
    theory_content = theory_content || E'\n\n## Hier bekommst du Rat\n\n' ||
      E'- **Baden-Württemberg:** Zebra-BW, kostenlos und vertraulich, Telefon 0761 48898296\n' ||
      E'- **Berlin:** SektenInfo Berlin, eine staatliche Beratungsstelle\n' ||
      E'- **Nordrhein-Westfalen:** Sekten-Info Nordrhein-Westfalen\n' ||
      E'- **Österreich:** Bundesstelle für Sektenfragen\n' ||
      E'- **Schweiz:** infoSekta, Telefon 044 454 80 80\n\n' ||
      E'Nicht jedes Bundesland hat eine eigene Stelle. Die Evangelische Zentralstelle für Weltanschauungsfragen führt eine Liste mit Beratungsstellen vor Ort. Alle Adressen stehen unten bei den Quellen.',
    sources = coalesce(sources, '[]'::jsonb) || $q$[
      {"title": "Zebra-BW, Baden-Württemberg", "url": "https://zebra-bw.de/"},
      {"title": "SektenInfo Berlin", "url": "https://www.berlin.de/sen/jugend/familie-und-kinder/sekteninfo-berlin/"},
      {"title": "Bundesstelle für Sektenfragen, Österreich", "url": "https://www.bundesstelle-sektenfragen.at/"},
      {"title": "infoSekta, Schweiz", "url": "https://www.infosekta.ch/"},
      {"title": "Beratungsstellen vor Ort, Liste der EZW", "url": "https://www.ezw-berlin.de/kontakt-u-beratung/kirchliche-beratungsstellen-vor-ort/"}
    ]$q$::jsonb
  WHERE module_code = 'V-32'
    AND theory_content NOT LIKE '%Zebra-BW%';

  -- Without the lesson there is nothing to remember; the next run tries again.
  IF EXISTS (SELECT 1 FROM public.vorhang_modules WHERE module_code = 'V-32') THEN
    INSERT INTO public.lektion_stand (key) VALUES ('v162:V-32');
  END IF;
END $mig$;
