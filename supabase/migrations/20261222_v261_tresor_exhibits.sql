-- Tresor: the exhibits of a file. Long chapters, both versions, open
-- questions, course of events, photos, documents, messages, recordings and
-- the money trail, each with its source. Same readers as the files.
-- Runs again on every push, so everything here can be repeated.

CREATE TABLE IF NOT EXISTS public.tresor_exhibits (
  id           text PRIMARY KEY,
  entry_id     text NOT NULL REFERENCES public.tresor_entries(id) ON DELETE CASCADE,
  part         text NOT NULL CHECK (part IN ('kapitel', 'andere', 'offiziell', 'frage', 'zeit', 'bild',
                                             'dokument', 'nachricht', 'ton', 'video', 'geld', 'zahl')),
  sort         integer NOT NULL DEFAULT 0,
  title        text NOT NULL,
  body         text NOT NULL DEFAULT '',
  date_text    text NOT NULL DEFAULT '',
  image_url    text NOT NULL DEFAULT '' CHECK (image_url = '' OR image_url ~ '^https://'),
  image_credit text NOT NULL DEFAULT '',
  media_url    text NOT NULL DEFAULT '' CHECK (media_url = '' OR media_url ~ '^https://'),
  source_title text NOT NULL DEFAULT '',
  source_url   text NOT NULL DEFAULT '' CHECK (source_url = '' OR source_url ~ '^https://'),
  data         jsonb NOT NULL DEFAULT '{}'::jsonb,
  -- A photo never goes without its credit, a statement never without its source.
  CHECK (image_url = '' OR image_credit <> ''),
  CHECK (part = 'bild' OR source_url <> '')
);
ALTER TABLE public.tresor_exhibits ADD COLUMN IF NOT EXISTS search tsvector
  GENERATED ALWAYS AS (to_tsvector('german', title || ' ' || body)) STORED;
CREATE INDEX IF NOT EXISTS tresor_exhibits_entry ON public.tresor_exhibits (entry_id, sort);
CREATE INDEX IF NOT EXISTS tresor_exhibits_search ON public.tresor_exhibits USING gin (search);

ALTER TABLE public.tresor_exhibits ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS tresor_write ON public.tresor_exhibits;
DROP POLICY IF EXISTS tresor_read ON public.tresor_exhibits;
REVOKE ALL ON public.tresor_exhibits FROM anon;
GRANT ALL ON public.tresor_exhibits TO service_role;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.tresor_exhibits TO authenticated;
CREATE POLICY tresor_write ON public.tresor_exhibits FOR ALL TO authenticated
  USING (public.tresor_is_root()) WITH CHECK (public.tresor_is_root());
CREATE POLICY tresor_read ON public.tresor_exhibits FOR SELECT TO authenticated
  USING (public.tresor_allowed());

-- Fills the exhibits of the files named in p_rows. Only for the migrations.
CREATE OR REPLACE FUNCTION public.tresor_fill_exhibits(p_rows jsonb) RETURNS integer
LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
DECLARE n integer;
BEGIN
  INSERT INTO public.tresor_exhibits AS t (id, entry_id, part, sort, title, body, date_text,
    image_url, image_credit, media_url, source_title, source_url, data)
  SELECT r.id, r.e, r.p, r.s, r.t, COALESCE(r.b, ''), COALESCE(r.d, ''), COALESCE(r.i, ''),
         COALESCE(r.ic, ''), COALESCE(r.m, ''), COALESCE(r.q, ''), COALESCE(r.u, ''), COALESCE(r.x, '{}'::jsonb)
  FROM jsonb_to_recordset(p_rows) AS r(id text, e text, p text, s integer, t text, b text, d text,
    i text, ic text, m text, q text, u text, x jsonb)
  JOIN public.tresor_entries en ON en.id = r.e
  ON CONFLICT (id) DO UPDATE SET entry_id = EXCLUDED.entry_id, part = EXCLUDED.part, sort = EXCLUDED.sort,
    title = EXCLUDED.title, body = EXCLUDED.body, date_text = EXCLUDED.date_text,
    image_url = EXCLUDED.image_url, image_credit = EXCLUDED.image_credit, media_url = EXCLUDED.media_url,
    source_title = EXCLUDED.source_title, source_url = EXCLUDED.source_url, data = EXCLUDED.data
  -- Unchanged rows stay untouched, so a repeated run costs little.
  WHERE (t.entry_id, t.part, t.sort, t.title, t.body, t.date_text, t.image_url, t.image_credit,
         t.media_url, t.source_title, t.source_url, t.data)
    IS DISTINCT FROM (EXCLUDED.entry_id, EXCLUDED.part, EXCLUDED.sort, EXCLUDED.title, EXCLUDED.body,
         EXCLUDED.date_text, EXCLUDED.image_url, EXCLUDED.image_credit, EXCLUDED.media_url,
         EXCLUDED.source_title, EXCLUDED.source_url, EXCLUDED.data);
  GET DIAGNOSTICS n = ROW_COUNT;
  RETURN n;
END $$;
REVOKE ALL ON FUNCTION public.tresor_fill_exhibits(jsonb) FROM PUBLIC, anon, authenticated;

-- The search also reads the exhibits. One hit per file, the best one.
CREATE OR REPLACE FUNCTION public.tresor_find(p_query text)
RETURNS TABLE (id text, world text, section text, kind text, title text, snippet text, rank real)
LANGUAGE sql STABLE SET search_path = '' AS $$
  WITH q AS (SELECT websearch_to_tsquery('german', left(btrim(COALESCE(p_query, '')), 200)) AS q),
  hits AS (
    SELECT e.id AS eid, ts_rank(e.search, q.q) * 1.5 AS r,
           e.summary || ' ' || e.analysis || ' ' || e.counter || ' ' || e.full_text AS txt
    FROM public.tresor_entries e, q WHERE e.search @@ q.q
    UNION ALL
    SELECT x.entry_id, ts_rank(x.search, q.q), x.title || ': ' || x.body
    FROM public.tresor_exhibits x, q WHERE x.search @@ q.q
  ),
  best AS (SELECT DISTINCT ON (h.eid) h.eid, h.r, h.txt FROM hits h ORDER BY h.eid, h.r DESC),
  top AS (SELECT * FROM best ORDER BY best.r DESC LIMIT 40)
  SELECT e.id, e.world, e.section, e.kind, e.title,
         ts_headline('german', t.txt, q.q,
           'StartSel=«, StopSel=», MaxWords=30, MinWords=12, MaxFragments=2, FragmentDelimiter=" … "'),
         t.r::real
  FROM top t JOIN public.tresor_entries e ON e.id = t.eid CROSS JOIN q
  WHERE length(btrim(COALESCE(p_query, ''))) >= 2
  ORDER BY 7 DESC, e.sort
$$;
REVOKE ALL ON FUNCTION public.tresor_find(text) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.tresor_find(text) TO authenticated;
