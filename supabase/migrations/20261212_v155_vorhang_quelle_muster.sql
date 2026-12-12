-- v155: Vorhang - Detektor lernt Muster je Quelle.
-- Anonymous and aggregated: per source only counters per technique and the
-- number of checked texts. No text, no user id, no IP is stored.
-- Written only by the worker (service role) through the function below.

CREATE TABLE IF NOT EXISTS public.vorhang_quelle_muster (
  quelle_key  text        NOT NULL,
  quelle_name text        NOT NULL,
  art         text        NOT NULL DEFAULT 'sonstiges',
  technik     text        NOT NULL,
  anzahl      integer     NOT NULL DEFAULT 0,
  updated_at  timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (quelle_key, technik)
);

CREATE INDEX IF NOT EXISTS vorhang_quelle_muster_texte_idx
  ON public.vorhang_quelle_muster (technik, anzahl DESC);

ALTER TABLE public.vorhang_quelle_muster ENABLE ROW LEVEL SECURITY;

-- No direct access for app users: the worker reads and writes with the
-- service role and only shows sources with at least three counted texts.
-- RLS stays on without any policy, so anon and authenticated see nothing.
DROP POLICY IF EXISTS vorhang_quelle_muster_read ON public.vorhang_quelle_muster;
REVOKE ALL ON TABLE public.vorhang_quelle_muster FROM PUBLIC;
REVOKE ALL ON TABLE public.vorhang_quelle_muster FROM anon, authenticated;
GRANT SELECT, INSERT, UPDATE ON TABLE public.vorhang_quelle_muster TO service_role;

-- One checked text: '_texte' counts texts, every technique once.
CREATE OR REPLACE FUNCTION public.vorhang_quelle_muster_zaehlen(
  p_quelle text, p_name text, p_art text, p_techniken text[]
) RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  t text;
BEGIN
  IF p_quelle IS NULL OR length(p_quelle) < 2 OR length(p_quelle) > 60 THEN
    RAISE EXCEPTION 'invalid source';
  END IF;
  INSERT INTO public.vorhang_quelle_muster (quelle_key, quelle_name, art, technik, anzahl)
  VALUES (p_quelle, left(coalesce(p_name, p_quelle), 60), coalesce(p_art, 'sonstiges'), '_texte', 1)
  ON CONFLICT (quelle_key, technik)
  DO UPDATE SET anzahl = vorhang_quelle_muster.anzahl + 1, updated_at = now();
  FOREACH t IN ARRAY coalesce(p_techniken, ARRAY[]::text[]) LOOP
    IF t ~ '^[a-z]{3,20}$' THEN
      INSERT INTO public.vorhang_quelle_muster (quelle_key, quelle_name, art, technik, anzahl)
      VALUES (p_quelle, left(coalesce(p_name, p_quelle), 60), coalesce(p_art, 'sonstiges'), t, 1)
      ON CONFLICT (quelle_key, technik)
      DO UPDATE SET anzahl = vorhang_quelle_muster.anzahl + 1, updated_at = now();
    END IF;
  END LOOP;
END;
$$;

REVOKE ALL ON FUNCTION public.vorhang_quelle_muster_zaehlen(text, text, text, text[]) FROM PUBLIC;
REVOKE ALL ON FUNCTION public.vorhang_quelle_muster_zaehlen(text, text, text, text[]) FROM anon, authenticated;
GRANT EXECUTE ON FUNCTION public.vorhang_quelle_muster_zaehlen(text, text, text, text[]) TO service_role;
