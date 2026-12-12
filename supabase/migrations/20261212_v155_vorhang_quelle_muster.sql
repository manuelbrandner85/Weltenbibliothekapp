-- v155: Vorhang - Detektor lernt Muster je Quelle.
-- Signed-in readers may count a checked text for a source, once per source.
-- Stored per contribution: the source key, a keyed hash of reader and
-- source (made in the worker, not reversible without its secret) and the
-- technique ids. No text, no user id, no IP.
-- A source is shown only with at least three different contributors, and
-- only if it is on the worker's fixed list of media and parties or an admin
-- released it (freigegeben_at). Everything here is read and written by the worker with the
-- service role only.

CREATE TABLE IF NOT EXISTS public.vorhang_quelle (
  quelle_key  text        PRIMARY KEY,
  quelle_name text        NOT NULL,
  art         text        NOT NULL DEFAULT 'sonstiges',
  -- On the fixed list: may be shown without review.
  frei        boolean     NOT NULL DEFAULT false,
  -- Review by an admin for sources not on the list. Written only by the
  -- worker with the service role, the decision only via an admin route.
  pruefen_seit    timestamptz,
  freigegeben_at  timestamptz,
  freigegeben_von text,
  abgelehnt_at    timestamptz,
  abgelehnt_von   text,
  created_at  timestamptz NOT NULL DEFAULT now(),
  CHECK (length(quelle_key) BETWEEN 2 AND 60)
);

CREATE TABLE IF NOT EXISTS public.vorhang_quelle_beitrag (
  quelle_key  text        NOT NULL REFERENCES public.vorhang_quelle (quelle_key) ON DELETE CASCADE,
  beitrag     text        NOT NULL,
  techniken   text[]      NOT NULL DEFAULT ARRAY[]::text[],
  created_at  timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (quelle_key, beitrag),
  CHECK (beitrag ~ '^[0-9a-f]{64}$')
);

ALTER TABLE public.vorhang_quelle ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.vorhang_quelle_beitrag ENABLE ROW LEVEL SECURITY;

-- No policies: anon and authenticated see and change nothing.
REVOKE ALL ON TABLE public.vorhang_quelle FROM PUBLIC;
REVOKE ALL ON TABLE public.vorhang_quelle FROM anon, authenticated;
REVOKE ALL ON TABLE public.vorhang_quelle_beitrag FROM PUBLIC;
REVOKE ALL ON TABLE public.vorhang_quelle_beitrag FROM anon, authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE public.vorhang_quelle TO service_role;
GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE public.vorhang_quelle_beitrag TO service_role;

-- One contribution. Returns the number of contributors of this source
-- afterwards, or -1 if this reader already counted for it.
CREATE OR REPLACE FUNCTION public.vorhang_quelle_beitragen(
  p_quelle text, p_name text, p_art text, p_frei boolean,
  p_beitrag text, p_techniken text[]
) RETURNS integer
LANGUAGE plpgsql
SET search_path = public
AS $$
DECLARE
  n integer;
  clean text[];
BEGIN
  IF p_quelle IS NULL OR length(p_quelle) < 2 OR length(p_quelle) > 60 THEN
    RAISE EXCEPTION 'invalid source';
  END IF;
  SELECT coalesce(array_agg(DISTINCT t), ARRAY[]::text[]) INTO clean
    FROM unnest(coalesce(p_techniken, ARRAY[]::text[])) AS t
   WHERE t ~ '^[a-z]{3,20}$';
  INSERT INTO public.vorhang_quelle (quelle_key, quelle_name, art, frei)
  VALUES (p_quelle, left(coalesce(p_name, p_quelle), 60), coalesce(p_art, 'sonstiges'), coalesce(p_frei, false))
  ON CONFLICT (quelle_key) DO NOTHING;
  INSERT INTO public.vorhang_quelle_beitrag (quelle_key, beitrag, techniken)
  VALUES (p_quelle, p_beitrag, clean)
  ON CONFLICT (quelle_key, beitrag) DO NOTHING;
  IF NOT FOUND THEN
    RETURN -1;
  END IF;
  SELECT count(*) INTO n FROM public.vorhang_quelle_beitrag WHERE quelle_key = p_quelle;
  RETURN n;
END;
$$;

-- Sources with at least p_min contributors.
CREATE OR REPLACE FUNCTION public.vorhang_quelle_liste(p_min integer)
RETURNS TABLE (quelle_key text, quelle_name text, art text, frei boolean,
               freigegeben boolean, abgelehnt boolean, beitraege bigint)
LANGUAGE sql
STABLE
SET search_path = public
AS $$
  SELECT q.quelle_key, q.quelle_name, q.art, q.frei,
         q.freigegeben_at IS NOT NULL AS freigegeben,
         q.abgelehnt_at IS NOT NULL AS abgelehnt,
         count(b.beitrag) AS beitraege
    FROM public.vorhang_quelle q
    JOIN public.vorhang_quelle_beitrag b ON b.quelle_key = q.quelle_key
   GROUP BY q.quelle_key, q.quelle_name, q.art, q.frei, q.freigegeben_at, q.abgelehnt_at
  HAVING count(b.beitrag) >= p_min
   ORDER BY beitraege DESC
   LIMIT 200;
$$;

-- Techniques of one source, counted over its contributors.
CREATE OR REPLACE FUNCTION public.vorhang_quelle_techniken(p_quelle text)
RETURNS TABLE (technik text, anzahl bigint)
LANGUAGE sql
STABLE
SET search_path = public
AS $$
  SELECT t AS technik, count(*) AS anzahl
    FROM public.vorhang_quelle_beitrag b, unnest(b.techniken) AS t
   WHERE b.quelle_key = p_quelle
   GROUP BY t;
$$;

REVOKE ALL ON FUNCTION public.vorhang_quelle_beitragen(text, text, text, boolean, text, text[]) FROM PUBLIC;
REVOKE ALL ON FUNCTION public.vorhang_quelle_beitragen(text, text, text, boolean, text, text[]) FROM anon, authenticated;
GRANT EXECUTE ON FUNCTION public.vorhang_quelle_beitragen(text, text, text, boolean, text, text[]) TO service_role;
REVOKE ALL ON FUNCTION public.vorhang_quelle_liste(integer) FROM PUBLIC;
REVOKE ALL ON FUNCTION public.vorhang_quelle_liste(integer) FROM anon, authenticated;
GRANT EXECUTE ON FUNCTION public.vorhang_quelle_liste(integer) TO service_role;
REVOKE ALL ON FUNCTION public.vorhang_quelle_techniken(text) FROM PUBLIC;
REVOKE ALL ON FUNCTION public.vorhang_quelle_techniken(text) FROM anon, authenticated;
GRANT EXECUTE ON FUNCTION public.vorhang_quelle_techniken(text) TO service_role;
