-- Weltenbibliothek 7.0: Freimaurer-Texte in alten Seed-Zeilen sachlich
-- richtigstellen. Alte Migrationen bleiben unveraendert; hier werden nur
-- die betroffenen Zeilen gezielt angepasst. Jede Anweisung ist idempotent:
-- sie greift nur, solange der alte Wortlaut noch in der Zeile steht.

-- 1) Allsehendes Auge (v120): Das Siegel der USA ist kein Freimaurer-Entwurf.
UPDATE public.vorhang_symbols
   SET origin = 'Christliche Ikonografie (Auge der Vorsehung, 17. Jh.). Auf '
             || 'dem Siegel der USA seit 1782, kein Entwurf von Freimaurern. '
             || 'Logen nutzen es erst seit dem späten 18. Jh. als Bild für '
             || 'Gott, der alles sieht.'
 WHERE slug = 'all-seeing-eye'
   AND origin LIKE '%aufgegriffen in Freimaurer-Symbolik%';

-- 2) Mysterienschulen (v97): keine ununterbrochene Linie bis zu den Logen.
UPDATE public.ursprung_topics
   SET detail_markdown = replace(
         detail_markdown,
         'aber Spuren leben in der Freimaurerei, der Esoterik und der Renaissance-Kunst weiter.',
         'ihre Bilder griffen später Renaissance-Kunst, Esoterik und die '
         || 'Freimaurerei des 18. Jahrhunderts wieder auf. Eine '
         || 'ununterbrochene Linie bis zu den Logen ist nicht belegt.')
 WHERE title = 'Die grossen Mysterienschulen'
   AND detail_markdown LIKE '%Spuren leben in der Freimaurerei%';

-- 3) Artefakt "Ring der verborgenen Macht" (v59): Logen nicht als
--    geheime Machtschmieden darstellen.
UPDATE public.artifacts
   SET description_de = 'Geschmiedet im Feuer einer alten Werkstatt. Sein '
                     || 'Träger erkennt Manipulation auf den ersten Blick.'
 WHERE key = 'noir_ring_der_macht'
   AND description_de LIKE '%geheimer Logen%';
