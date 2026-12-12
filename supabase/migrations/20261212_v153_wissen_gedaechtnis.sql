-- v153: "Gedaechtnis der Bibliothek" -- shared knowledge memory of all four worlds.
--
-- Filled only by the Cloudflare Worker (service role, cron + /api/wissen/index),
-- read by everybody through the worker routes /api/wissen/*.
--
--   wissen_quellen      text passages of the app's content tables with a
--                       bge-m3 embedding (1024 dims) and their place in the app
--   wissen_begriffe     persons, organisations, places, events and terms
--   wissen_fundstellen  which term occurs in which passage
--   wissen_verbindungen terms that occur together (weight = shared passages)
--   wissen_luecken      questions "Frag die Bibliothek" found nothing for,
--                       anonymous (normalised text + count, no user id)
--   wissen_index_stand  how far the indexer got per content table
--
-- The older user graph (knowledge_graph_nodes/_edges, "Mein Wissensnetz")
-- stays untouched: it holds nodes people draw themselves.
-- Re-runnable: IF NOT EXISTS / OR REPLACE everywhere, no data is deleted.

CREATE EXTENSION IF NOT EXISTS vector WITH SCHEMA extensions;

-- ── Passages ────────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS public.wissen_quellen (
  id            BIGSERIAL PRIMARY KEY,
  quelle_tabelle TEXT NOT NULL,
  quelle_id     TEXT NOT NULL,
  abschnitt     INT  NOT NULL DEFAULT 0,
  welt          TEXT NOT NULL CHECK (welt IN ('materie','energie','vorhang','ursprung')),
  titel         TEXT NOT NULL,
  -- Where the passage lives in the app: {"art": "...", "id": "...", "code": "..."}
  ort           JSONB NOT NULL DEFAULT '{}'::jsonb,
  text          TEXT NOT NULL,
  quelle_url    TEXT,
  text_hash     TEXT NOT NULL,
  embedding     extensions.vector(1024),
  -- Evidence: belegt | berichtet | umstritten | offen (null = not judged yet)
  beleg_stufe   TEXT CHECK (beleg_stufe IS NULL OR beleg_stufe IN ('belegt','berichtet','umstritten','offen')),
  beleg_grund   TEXT,
  begriffe_am   TIMESTAMPTZ,
  updated_at    TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE (quelle_tabelle, quelle_id, abschnitt)
);

CREATE INDEX IF NOT EXISTS idx_wissen_quellen_welt ON public.wissen_quellen (welt);
CREATE INDEX IF NOT EXISTS idx_wissen_quellen_offen
  ON public.wissen_quellen (id) WHERE embedding IS NULL OR begriffe_am IS NULL;
CREATE INDEX IF NOT EXISTS idx_wissen_quellen_embedding
  ON public.wissen_quellen USING hnsw (embedding extensions.vector_cosine_ops);
CREATE INDEX IF NOT EXISTS idx_wissen_quellen_text
  ON public.wissen_quellen USING GIN (to_tsvector('german', titel || ' ' || text));

-- ── Terms ───────────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS public.wissen_begriffe (
  id            BIGSERIAL PRIMARY KEY,
  schluessel    TEXT NOT NULL UNIQUE,
  name          TEXT NOT NULL,
  art           TEXT NOT NULL DEFAULT 'begriff'
                CHECK (art IN ('person','firma','ort','ereignis','begriff')),
  beschreibung  TEXT,
  welten        TEXT[] NOT NULL DEFAULT '{}',
  anzahl        INT NOT NULL DEFAULT 0,
  updated_at    TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS idx_wissen_begriffe_name
  ON public.wissen_begriffe USING GIN (to_tsvector('simple', name));

CREATE TABLE IF NOT EXISTS public.wissen_fundstellen (
  begriff_id BIGINT NOT NULL REFERENCES public.wissen_begriffe(id) ON DELETE CASCADE,
  quelle_id  BIGINT NOT NULL REFERENCES public.wissen_quellen(id) ON DELETE CASCADE,
  PRIMARY KEY (begriff_id, quelle_id)
);
CREATE INDEX IF NOT EXISTS idx_wissen_fundstellen_quelle ON public.wissen_fundstellen (quelle_id);

CREATE TABLE IF NOT EXISTS public.wissen_verbindungen (
  a_id    BIGINT NOT NULL REFERENCES public.wissen_begriffe(id) ON DELETE CASCADE,
  b_id    BIGINT NOT NULL REFERENCES public.wissen_begriffe(id) ON DELETE CASCADE,
  gewicht INT NOT NULL DEFAULT 1,
  PRIMARY KEY (a_id, b_id),
  CHECK (a_id < b_id)
);
CREATE INDEX IF NOT EXISTS idx_wissen_verbindungen_b ON public.wissen_verbindungen (b_id);

-- ── Gaps (admin list) ───────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS public.wissen_luecken (
  schluessel TEXT PRIMARY KEY,
  frage      TEXT NOT NULL,
  welt       TEXT,
  anzahl     INT NOT NULL DEFAULT 1,
  erste      TIMESTAMPTZ NOT NULL DEFAULT now(),
  letzte     TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.wissen_index_stand (
  quelle_tabelle TEXT PRIMARY KEY,
  zuletzt        TIMESTAMPTZ NOT NULL DEFAULT now(),
  anzahl         INT NOT NULL DEFAULT 0
);

-- ── RLS: public read of the memory, writes only via service role ────────────
ALTER TABLE public.wissen_quellen      ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.wissen_begriffe     ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.wissen_fundstellen  ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.wissen_verbindungen ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.wissen_luecken      ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.wissen_index_stand  ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS wissen_quellen_lesen ON public.wissen_quellen;
CREATE POLICY wissen_quellen_lesen ON public.wissen_quellen FOR SELECT USING (true);
DROP POLICY IF EXISTS wissen_begriffe_lesen ON public.wissen_begriffe;
CREATE POLICY wissen_begriffe_lesen ON public.wissen_begriffe FOR SELECT USING (true);
DROP POLICY IF EXISTS wissen_fundstellen_lesen ON public.wissen_fundstellen;
CREATE POLICY wissen_fundstellen_lesen ON public.wissen_fundstellen FOR SELECT USING (true);
DROP POLICY IF EXISTS wissen_verbindungen_lesen ON public.wissen_verbindungen;
CREATE POLICY wissen_verbindungen_lesen ON public.wissen_verbindungen FOR SELECT USING (true);
-- wissen_luecken / wissen_index_stand: no policy = only the service role.

GRANT SELECT ON public.wissen_quellen, public.wissen_begriffe,
  public.wissen_fundstellen, public.wissen_verbindungen TO anon, authenticated;

-- ── Similarity search ───────────────────────────────────────────────────────
CREATE OR REPLACE FUNCTION public.wissen_suche(
  frage_embedding extensions.vector(1024),
  anzahl INT DEFAULT 8,
  nur_welt TEXT DEFAULT NULL
)
RETURNS TABLE (
  id BIGINT, welt TEXT, titel TEXT, ort JSONB, text TEXT, quelle_url TEXT,
  beleg_stufe TEXT, beleg_grund TEXT, aehnlichkeit FLOAT
)
LANGUAGE sql STABLE
SET search_path = public, extensions
AS $$
  SELECT q.id, q.welt, q.titel, q.ort, q.text, q.quelle_url,
         q.beleg_stufe, q.beleg_grund,
         1 - (q.embedding <=> frage_embedding) AS aehnlichkeit
  FROM public.wissen_quellen q
  WHERE q.embedding IS NOT NULL
    AND (nur_welt IS NULL OR q.welt = nur_welt)
  ORDER BY q.embedding <=> frage_embedding
  LIMIT LEAST(GREATEST(anzahl, 1), 30);
$$;

-- Passages of other worlds that are close to a stored passage ("Bruecken").
CREATE OR REPLACE FUNCTION public.wissen_bruecken(
  tabelle TEXT, eintrag TEXT, anzahl INT DEFAULT 4
)
RETURNS TABLE (
  id BIGINT, welt TEXT, titel TEXT, ort JSONB, text TEXT, aehnlichkeit FLOAT
)
LANGUAGE sql STABLE
SET search_path = public, extensions
AS $$
  WITH eigen AS (
    SELECT welt, quelle_id, embedding FROM public.wissen_quellen
    WHERE quelle_tabelle = tabelle AND quelle_id = eintrag AND embedding IS NOT NULL
    ORDER BY abschnitt LIMIT 3
  ), treffer AS (
    SELECT DISTINCT ON (q.quelle_tabelle, q.quelle_id)
           q.id, q.welt, q.titel, q.ort, q.text,
           1 - (q.embedding <=> e.embedding) AS aehnlichkeit
    FROM eigen e
    JOIN public.wissen_quellen q
      ON q.embedding IS NOT NULL AND q.welt <> e.welt
    ORDER BY q.quelle_tabelle, q.quelle_id, q.embedding <=> e.embedding
  )
  SELECT * FROM treffer ORDER BY aehnlichkeit DESC LIMIT LEAST(GREATEST(anzahl, 1), 12);
$$;

-- Counts a question without an answer. Called by the worker only.
CREATE OR REPLACE FUNCTION public.wissen_luecke_zaehlen(
  p_schluessel TEXT, p_frage TEXT, p_welt TEXT
)
RETURNS VOID
LANGUAGE sql
SET search_path = public
AS $$
  INSERT INTO public.wissen_luecken (schluessel, frage, welt)
  VALUES (left(p_schluessel, 200), left(p_frage, 300), p_welt)
  ON CONFLICT (schluessel) DO UPDATE
    SET anzahl = public.wissen_luecken.anzahl + 1,
        letzte = now(),
        frage  = EXCLUDED.frage;
$$;

-- Stores the terms of one passage: terms (merged by key), where they occur,
-- which terms occur together, and the evidence level of the passage.
CREATE OR REPLACE FUNCTION public.wissen_begriffe_merken(
  p_quelle BIGINT, p_welt TEXT, p_begriffe JSONB, p_beleg JSONB
)
RETURNS VOID
LANGUAGE plpgsql
SET search_path = public
AS $fn$
DECLARE
  ids BIGINT[] := '{}';
  b   JSONB;
  bid BIGINT;
  i   INT;
  j   INT;
BEGIN
  FOR b IN SELECT * FROM jsonb_array_elements(COALESCE(p_begriffe, '[]'::jsonb)) LOOP
    CONTINUE WHEN COALESCE(b->>'schluessel', '') = '' OR COALESCE(b->>'name', '') = '';
    INSERT INTO public.wissen_begriffe (schluessel, name, art, beschreibung, welten)
    VALUES (
      left(b->>'schluessel', 120), left(b->>'name', 80),
      CASE WHEN b->>'art' IN ('person','firma','ort','ereignis','begriff') THEN b->>'art' ELSE 'begriff' END,
      NULLIF(left(b->>'beschreibung', 240), ''), ARRAY[p_welt]
    )
    ON CONFLICT (schluessel) DO UPDATE SET
      welten = CASE WHEN p_welt = ANY (public.wissen_begriffe.welten)
                    THEN public.wissen_begriffe.welten
                    ELSE public.wissen_begriffe.welten || p_welt END,
      beschreibung = COALESCE(public.wissen_begriffe.beschreibung, EXCLUDED.beschreibung),
      updated_at = now()
    RETURNING id INTO bid;

    INSERT INTO public.wissen_fundstellen (begriff_id, quelle_id)
    VALUES (bid, p_quelle) ON CONFLICT DO NOTHING;
    IF FOUND THEN
      UPDATE public.wissen_begriffe SET anzahl = anzahl + 1 WHERE id = bid;
    END IF;
    IF NOT bid = ANY (ids) THEN ids := ids || bid; END IF;
  END LOOP;

  FOR i IN 1 .. COALESCE(array_length(ids, 1), 0) LOOP
    FOR j IN i + 1 .. array_length(ids, 1) LOOP
      INSERT INTO public.wissen_verbindungen (a_id, b_id, gewicht)
      VALUES (LEAST(ids[i], ids[j]), GREATEST(ids[i], ids[j]), 1)
      ON CONFLICT (a_id, b_id) DO UPDATE
        SET gewicht = public.wissen_verbindungen.gewicht + 1;
    END LOOP;
  END LOOP;

  UPDATE public.wissen_quellen SET
    begriffe_am = now(),
    beleg_stufe = CASE WHEN p_beleg->>'stufe' IN ('belegt','berichtet','umstritten','offen')
                       THEN p_beleg->>'stufe' ELSE beleg_stufe END,
    beleg_grund = COALESCE(NULLIF(left(p_beleg->>'grund', 240), ''), beleg_grund)
  WHERE id = p_quelle;
END;
$fn$;

REVOKE ALL ON FUNCTION public.wissen_luecke_zaehlen(TEXT, TEXT, TEXT) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.wissen_begriffe_merken(BIGINT, TEXT, JSONB, JSONB) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.wissen_suche(extensions.vector, INT, TEXT) TO anon, authenticated;
GRANT EXECUTE ON FUNCTION public.wissen_bruecken(TEXT, TEXT, INT) TO anon, authenticated;
GRANT EXECUTE ON FUNCTION public.wissen_luecke_zaehlen(TEXT, TEXT, TEXT) TO service_role;
GRANT EXECUTE ON FUNCTION public.wissen_begriffe_merken(BIGINT, TEXT, JSONB, JSONB) TO service_role;
