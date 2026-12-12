-- v156: votes of "Versteckte Botschaften" (Vorhang). Safe to run again.
--
-- One changeable vote per person and case. "person" is a keyed hash made by the
-- worker (HMAC of person and case), never an account or device id. Only the
-- worker reads and writes; results leave the database as sums.

CREATE TABLE IF NOT EXISTS public.botschaft_stimme (
  fall        text        NOT NULL CHECK (fall ~ '^[a-z0-9_]{3,40}$'),
  person      text        NOT NULL CHECK (person ~ '^[0-9a-f]{64}$'),
  antwort     text        NOT NULL CHECK (antwort IN ('absicht', 'zufall', 'nichts', 'unklar')),
  geaendert_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (fall, person)
);

ALTER TABLE public.botschaft_stimme ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.botschaft_stimme FROM PUBLIC;
REVOKE ALL ON public.botschaft_stimme FROM anon, authenticated;
GRANT ALL ON public.botschaft_stimme TO service_role;

-- Own vote; the sums only if there is one.
CREATE OR REPLACE FUNCTION public.botschaft_ergebnis(p_fall text, p_person text)
RETURNS jsonb
LANGUAGE sql
STABLE
SET search_path = public
AS $$
  SELECT jsonb_build_object(
    'eigene', s.antwort,
    'summen', (
      SELECT jsonb_object_agg(z.antwort, z.n)
        FROM (SELECT antwort, count(*) AS n
                FROM public.botschaft_stimme
               WHERE fall = p_fall
               GROUP BY antwort) AS z
    )
  )
  FROM public.botschaft_stimme AS s
  WHERE s.fall = p_fall AND s.person = p_person;
$$;

-- Casts or changes the vote and returns the result.
CREATE OR REPLACE FUNCTION public.botschaft_abstimmen(p_fall text, p_person text, p_antwort text)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = public
AS $$
BEGIN
  INSERT INTO public.botschaft_stimme (fall, person, antwort)
  VALUES (p_fall, p_person, p_antwort)
  ON CONFLICT (fall, person)
  DO UPDATE SET antwort = EXCLUDED.antwort, geaendert_at = now();
  RETURN public.botschaft_ergebnis(p_fall, p_person);
END;
$$;

REVOKE ALL ON FUNCTION public.botschaft_ergebnis(text, text) FROM PUBLIC;
REVOKE ALL ON FUNCTION public.botschaft_ergebnis(text, text) FROM anon, authenticated;
GRANT EXECUTE ON FUNCTION public.botschaft_ergebnis(text, text) TO service_role;
REVOKE ALL ON FUNCTION public.botschaft_abstimmen(text, text, text) FROM PUBLIC;
REVOKE ALL ON FUNCTION public.botschaft_abstimmen(text, text, text) FROM anon, authenticated;
GRANT EXECUTE ON FUNCTION public.botschaft_abstimmen(text, text, text) TO service_role;
